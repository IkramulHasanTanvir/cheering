import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:cheering/core/errors/app_exception.dart';
import 'package:cheering/core/maps/map_location.dart';
import 'package:cheering/core/services/current_location_service.dart';
import 'package:cheering/core/services/map_location_service.dart';
import 'package:cheering/features/address/domain/entities/active_address.dart';
import 'package:cheering/features/address/domain/entities/address.dart';
import 'package:cheering/features/address/domain/repositories/address_repository.dart';
import 'package:cheering/features/address/presentation/bloc/address_event.dart';
import 'package:cheering/features/address/presentation/bloc/address_state.dart';

/// Saved addresses, the current-location row, and which one is active.
///
/// App-wide. Keeps [ActiveAddress] in sync so other features know where to
/// deliver.
final class AddressBloc extends Bloc<AddressEvent, AddressState> {
  AddressBloc({
    required this._repository,
    required this._activeAddress,
    required this._currentLocation,
    required this._mapLocation,
  }) : super(const AddressState()) {
    on<AddressesRequested>(_onRequested, transformer: restartable());
    on<AddressMutation>(_onMutation, transformer: sequential());
    on<CurrentLocationRequested>(
      _onCurrentLocationRequested,
      transformer: droppable(),
    );
    on<CurrentLocationPicked>(
      (event, emit) => emit(
        state.copyWith(
          activeDefaultId: Address.currentLocationId,
          currentLocationAddress: event.address,
        ),
      ),
    );
    on<ActiveAddressSelected>(
      (event, emit) => emit(state.copyWith(activeDefaultId: event.id)),
    );
    on<AddressMutationReset>(
      (event, emit) =>
          emit(state.copyWith(mutationStatus: AddressMutationStatus.initial)),
    );
    on<AddressesCleared>(_onCleared);
  }

  /// A cached GPS fix this recent is good enough for the current-location row;
  /// a cold fix can take several seconds.
  static const Duration _locationCacheAge = Duration(minutes: 5);

  final AddressRepository _repository;
  final ActiveAddress _activeAddress;
  final CurrentLocationService _currentLocation;
  final MapLocationService _mapLocation;

  Future<void> _onRequested(
    AddressesRequested event,
    Emitter<AddressState> emit,
  ) async {
    if (state.addresses.isEmpty) {
      emit(state.copyWith(status: AddressStatus.loading));
    }

    await emit.forEach<List<Address>>(
      _repository.watchAddresses(),
      onData: (addresses) => state.copyWith(
        status: AddressStatus.success,
        addresses: addresses,
        activeDefaultId:
            addresses.where((a) => a.isDefault).firstOrNull?.id ??
            state.activeDefaultId ??
            Address.currentLocationId,
      ),
      // Keep showing what we already have rather than replacing it with an
      // error the user can't act on.
      onError: (error, _) => state.addresses.isNotEmpty
          ? state
          : state.copyWith(
              status: AddressStatus.failure,
              failure: AppException.from(error),
            ),
    );
  }

  Future<void> _onMutation(
    AddressMutation event,
    Emitter<AddressState> emit,
  ) async {
    if (event case DefaultAddressChanged(:final id)) {
      // Switch the selection right away; the server confirms below.
      emit(state.copyWith(activeDefaultId: id));
    }
    emit(state.copyWith(mutationStatus: AddressMutationStatus.loading));

    try {
      switch (event) {
        case AddressSaved(:final draft, addressId: final id?):
          await _repository.update(id, draft);
        case AddressSaved(:final draft):
          final created = await _repository.create(draft);
          emit(state.copyWith(activeDefaultId: created.id));
        case AddressDeleted(:final id):
          await _repository.delete(id);
        case DefaultAddressChanged(:final id):
          await _repository.setDefault(id);
      }
      emit(state.copyWith(mutationStatus: AddressMutationStatus.success));
      add(const AddressesRequested());
    } catch (error) {
      emit(
        state.copyWith(
          mutationStatus: AddressMutationStatus.failure,
          failure: AppException.from(error),
        ),
      );
    }
  }

  Future<void> _onCurrentLocationRequested(
    CurrentLocationRequested event,
    Emitter<AddressState> emit,
  ) async {
    final activeId =
        _activeAddress.address?.id ??
        state.addresses.where((a) => a.isDefault).firstOrNull?.id ??
        Address.currentLocationId;
    emit(state.copyWith(activeDefaultId: activeId, isFetchingLocation: true));

    // Resolve first, then read `state`. Dart evaluates the receiver before the
    // arguments, so inlining the await would copy a snapshot taken before the
    // GPS wait and wipe any addresses that loaded during it.
    final current = await _resolveCurrentLocation(
      isDefault: activeId == Address.currentLocationId,
    );
    emit(
      state.copyWith(
        currentLocationAddress: current,
        isFetchingLocation: false,
      ),
    );
  }

  Future<Address> _resolveCurrentLocation({required bool isDefault}) async {
    try {
      final result = await _currentLocation.fetchCurrentLocation(
        maxCacheAge: _locationCacheAge,
      );
      final latLng = result.latLng;
      if (latLng == null) return _unresolvedCurrentLocation(isDefault);

      final outcome = await _mapLocation.reverseGeocode(
        latLng,
        ignoreDistanceCheck: true,
      );
      final snapshot = outcome is ReverseGeocodeResolved
          ? outcome.snapshot
          : null;
      if (snapshot == null) {
        debugPrint('[AddressBloc] have a fix but no address for it');
      }

      // The coordinates are real even when the address lookup fails, so keep
      // them — the row stays usable instead of dropping to the placeholder.
      return Address(
        id: Address.currentLocationId,
        label: snapshot?.area ?? 'Current Location',
        streetAddress: snapshot?.address ?? MapLocationDefaults.unknownLabel,
        latitude: latLng.latitude,
        longitude: latLng.longitude,
        isDefault: isDefault,
      );
    } catch (e) {
      debugPrint('[AddressBloc] current location lookup threw: $e');
      return _unresolvedCurrentLocation(isDefault);
    }
  }

  static Address _unresolvedCurrentLocation(bool isDefault) => Address(
    id: Address.currentLocationId,
    label: 'Current Location',
    streetAddress: 'Tap to pick location',
    latitude: 0,
    longitude: 0,
    isDefault: isDefault,
  );

  void _onCleared(AddressesCleared event, Emitter<AddressState> emit) {
    _activeAddress.clear();
    emit(const AddressState());
    add(const CurrentLocationRequested());
  }

  @override
  void onChange(Change<AddressState> change) {
    super.onChange(change);
    final previous = change.currentState;
    final next = change.nextState;
    final selectionChanged =
        previous.activeDefaultId != next.activeDefaultId ||
        previous.currentLocationAddress != next.currentLocationAddress ||
        previous.addresses != next.addresses;
    if (!selectionChanged) return;

    if (next.activeAddress case final active?) _activeAddress.set(active);
  }

  @override
  Future<void> close() {
    _mapLocation.dispose();
    return super.close();
  }
}

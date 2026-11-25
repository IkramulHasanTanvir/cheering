import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import 'package:cheering/core/errors/app_exception.dart';
import 'package:cheering/features/address/domain/entities/address.dart';

enum AddressStatus { initial, loading, success, failure }

enum AddressMutationStatus { initial, loading, success, failure }

/// The saved-address list and the current-location row derived from GPS.
///
/// The map picker and the add/edit form keep their own state in
/// `MapPickerCubit` / `AddressFormCubit`, so nothing here churns while the user
/// pans a map or types in a form field.
@immutable
final class AddressState extends Equatable {
  const AddressState({
    this.status = AddressStatus.initial,
    this.mutationStatus = AddressMutationStatus.initial,
    this.addresses = const [],
    this.failure,
    this.currentLocationAddress,
    this.isFetchingLocation = true,
    this.activeDefaultId,
  });

  final AddressStatus status;
  final AddressMutationStatus mutationStatus;
  final List<Address> addresses;
  final AppException? failure;
  final Address? currentLocationAddress;
  final bool isFetchingLocation;
  final String? activeDefaultId;

  bool get isLoading => status == AddressStatus.loading && addresses.isEmpty;

  bool get isSaving => mutationStatus == AddressMutationStatus.loading;

  /// The current-location row followed by the saved addresses.
  List<Address> get displayAddresses => [?currentLocationAddress, ...addresses];

  Address? get activeAddress =>
      displayAddresses.where((a) => a.id == activeDefaultId).firstOrNull;

  AddressState copyWith({
    AddressStatus? status,
    AddressMutationStatus? mutationStatus,
    List<Address>? addresses,
    AppException? failure,
    Address? currentLocationAddress,
    bool? isFetchingLocation,
    String? activeDefaultId,
  }) => AddressState(
    status: status ?? this.status,
    mutationStatus: mutationStatus ?? this.mutationStatus,
    addresses: addresses ?? this.addresses,
    failure: failure ?? this.failure,
    currentLocationAddress:
        currentLocationAddress ?? this.currentLocationAddress,
    isFetchingLocation: isFetchingLocation ?? this.isFetchingLocation,
    activeDefaultId: activeDefaultId ?? this.activeDefaultId,
  );

  @override
  List<Object?> get props => [
    status,
    mutationStatus,
    addresses,
    failure,
    currentLocationAddress,
    isFetchingLocation,
    activeDefaultId,
  ];
}

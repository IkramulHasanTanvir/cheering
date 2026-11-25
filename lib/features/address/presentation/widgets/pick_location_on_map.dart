import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import 'package:cheering/core/maps/map_location.dart';
import 'package:cheering/core/router/route_paths.dart';
import 'package:cheering/features/address/domain/entities/address.dart';

/// Opens the map picker. Returns `null` when the user backs out.
Future<MapAddressSnapshot?> pickLocationOnMap(
  BuildContext context, {
  bool focusSearch = false,
}) => context.push<MapAddressSnapshot>(
  RoutePaths.manualAddressMap,
  extra: focusSearch,
);

extension MapAddressSnapshotToAddress on MapAddressSnapshot {
  /// The picked spot as an address. Defaults describe the device-only
  /// "current location" row.
  Address toAddress({
    String id = Address.currentLocationId,
    AddressType type = AddressType.other,
    bool isDefault = true,
  }) => Address(
    id: id,
    type: type,
    label: area,
    streetAddress: address,
    city: area,
    latitude: position.latitude,
    longitude: position.longitude,
    isDefault: isDefault,
  );
}

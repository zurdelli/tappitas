import 'package:geocoding/geocoding.dart';
import 'package:location/location.dart' hide Location;
import 'package:location/location.dart' as device;

/// City and country where the phone is, or null if the user does not allow it.
/// Throws when the place cannot be found.
Future<String?> currentPlace() async {
  final location = device.Location();
  if (!await location.serviceEnabled() && !await location.requestService()) {
    return null;
  }

  var permission = await location.hasPermission();
  if (permission == PermissionStatus.denied) {
    permission = await location.requestPermission();
  }
  // The approximate location is enough to get the city.
  if (permission != PermissionStatus.granted &&
      permission != PermissionStatus.grantedLimited) {
    return null;
  }

  final position =
      await location.getLocation().timeout(const Duration(seconds: 30));
  final places = await Geocoding()
      .placemarkFromCoordinates(position.latitude, position.longitude);
  if (places.isEmpty) throw StateError('No place for these coordinates');

  final place = [places.first.locality, places.first.country]
      .where((name) => name != null && name.isNotEmpty)
      .join(', ');
  if (place.isEmpty) throw StateError('The place has no name');
  return place;
}

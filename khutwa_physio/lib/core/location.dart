import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

/// Why [currentLocation] couldn't produce a position.
enum LocationProblem { serviceOff, denied, deniedForever, unavailable }

class LocationResult {
  const LocationResult.ok(LatLng this.point) : problem = null;
  const LocationResult.failed(LocationProblem this.problem) : point = null;

  final LatLng? point;
  final LocationProblem? problem;
}

/// The device's current position, asking for permission when needed.
/// Never throws — callers get a [LocationProblem] to explain instead.
Future<LocationResult> currentLocation() async {
  try {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return const LocationResult.failed(LocationProblem.serviceOff);
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      return const LocationResult.failed(LocationProblem.denied);
    }
    if (permission == LocationPermission.deniedForever) {
      return const LocationResult.failed(LocationProblem.deniedForever);
    }
    final pos = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 15)),
    );
    return LocationResult.ok(LatLng(pos.latitude, pos.longitude));
  } catch (_) {
    return const LocationResult.failed(LocationProblem.unavailable);
  }
}

/// Bilingual explanation for a failed lookup.
String describeLocationProblem(LocationProblem p, bool arabic) => switch (p) {
      LocationProblem.serviceOff => arabic ? 'خدمة الموقع مغلقة في الجهاز' : 'Location services are turned off',
      LocationProblem.denied => arabic ? 'لم يتم السماح بالوصول للموقع' : 'Location permission was not granted',
      LocationProblem.deniedForever =>
        arabic ? 'الوصول للموقع مرفوض — فعّله من إعدادات الجهاز' : 'Location is blocked — enable it in the device settings',
      LocationProblem.unavailable => arabic ? 'تعذّر تحديد موقعك' : 'Could not determine your location',
    };

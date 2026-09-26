import 'package:url_launcher/url_launcher.dart';

/// Opens turn-by-turn directions in the device's maps app (Google Maps on
/// Android, and on iOS when installed; the browser otherwise). Falls back
/// to a text search when the address has no pin. Returns false if nothing
/// could be opened.
Future<bool> openDirections({double? lat, double? lng, String address = ''}) async {
  final destination = lat != null && lng != null ? '$lat,$lng' : address;
  if (destination.trim().isEmpty) return false;
  final uri = Uri.https('www.google.com', '/maps/dir/', {'api': '1', 'destination': destination});
  return launchUrl(uri, mode: LaunchMode.externalApplication);
}

/// Opens the dialer with [phone] filled in.
Future<bool> callPhone(String phone) async {
  if (phone.trim().isEmpty) return false;
  return launchUrl(Uri(scheme: 'tel', path: phone.trim()));
}

/// Opens Waze navigation to the point (the app if installed, else the web).
Future<bool> openWaze({required double lat, required double lng}) {
  final uri = Uri.https('waze.com', '/ul', {'ll': '$lat,$lng', 'navigate': 'yes'});
  return launchUrl(uri, mode: LaunchMode.externalApplication);
}

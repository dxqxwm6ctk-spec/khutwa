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

/// Opens a WhatsApp chat with [phone] (international digits, e.g.
/// 962770600234), optionally with [text] typed in.
Future<bool> openWhatsapp(String phone, {String text = ''}) {
  final digits = phone.replaceAll(RegExp(r'\D'), '');
  if (digits.isEmpty) return Future.value(false);
  final uri = Uri.https('wa.me', '/$digits', {if (text.isNotEmpty) 'text': text});
  return launchUrl(uri, mode: LaunchMode.externalApplication);
}

/// Opens Waze navigation to the point (the app if installed, else the web).
Future<bool> openWaze({required double lat, required double lng}) {
  final uri = Uri.https('waze.com', '/ul', {'ll': '$lat,$lng', 'navigate': 'yes'});
  return launchUrl(uri, mode: LaunchMode.externalApplication);
}

// Web-only geocoding using the Google Maps JavaScript API via JS interop.
import 'dart:async';
import 'dart:js' as js;

// Web-only geocoding using the Google Maps JavaScript API via dart:js.
// This file is imported only on web builds via conditional imports.
// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use, non_constant_identifier_names, undefined_function
// This file is conditionally imported only on web builds.
Future<Map<String, double>?> geocodeWeb(String query) async {
  final completer = Completer<Map<String, double>?>();
  try {
    final google = js.context['google'];
    if (google == null) return null;

    final maps = google['maps'];
    final Geocoder = maps['Geocoder'];
    final geocoder = js.JsObject(Geocoder);

    void callback(results, status) {
      try {
        if (status == 'OK' && results != null) {
          final first = results[0];
          final geometry = first['geometry'];
          final location = geometry['location'];
          final lat = location.callMethod('lat');
          final lng = location.callMethod('lng');
          final latD = (lat is num) ? lat.toDouble() : double.tryParse(lat.toString());
          final lonD = (lng is num) ? lng.toDouble() : double.tryParse(lng.toString());
          if (latD != null && lonD != null) {
            completer.complete({'lat': latD, 'lng': lonD});
            return;
          }
        }
      } catch (_) {
        // fall through to complete null
      }
      completer.complete(null);
    }

    geocoder.callMethod('geocode', [js.JsObject.jsify({'address': query}), js.allowInterop(callback)]);
  } catch (_) {
    if (!completer.isCompleted) completer.complete(null);
  }
  return completer.future;
}

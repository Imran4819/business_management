// Fallback stub for non-web platforms. Returns null so caller falls back to other geocoders.

Future<Map<String, double>?> geocodeWeb(String query) async {
  return null;
}

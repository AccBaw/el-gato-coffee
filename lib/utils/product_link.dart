/// Only catalogue links are accepted here. Supabase handles auth callbacks.
int? parseProductLink(Uri uri) {
  if (uri.scheme != 'narxoz' ||
      uri.host != 'store' ||
      uri.userInfo.isNotEmpty ||
      uri.hasPort ||
      uri.hasQuery ||
      uri.hasFragment) {
    return null;
  }
  final segments = uri.pathSegments;
  if (segments.length != 2 || segments.first != 'product') return null;
  return parseProductId(segments.last);
}

int? parseProductId(String? value) {
  if (value == null || !RegExp(r'^[1-9][0-9]{0,8}$').hasMatch(value)) {
    return null;
  }
  return int.tryParse(value);
}

import '../constants/api_constants.dart';

/// Rewrites API-generated `/storage/...` URLs to the host the app uses for API calls.
///
/// Laravel stores `APP_URL` in photo/avatar URLs (often `localhost`), while the
/// mobile app may target a LAN IP from `API_BASE_URL`.
String? resolveMediaUrl(String? url) {
  if (url == null || url.isEmpty) {
    return null;
  }

  final mediaUri = Uri.tryParse(url);
  if (mediaUri == null) {
    return url;
  }

  if (!mediaUri.path.startsWith('/storage/')) {
    return url;
  }

  final apiUri = Uri.parse(ApiConstants.baseUrl);

  return mediaUri
      .replace(
        scheme: apiUri.scheme,
        host: apiUri.host,
        port: apiUri.hasPort ? apiUri.port : null,
      )
      .toString();
}

import 'package:url_launcher/url_launcher.dart';

/// "example.com/repo" -> "https://example.com/repo"
String normalizeWebUrl(String raw) {
  final value = raw.trim();
  final hasScheme = value.startsWith('http://') || value.startsWith('https://');
  return hasScheme ? value : 'https://$value';
}

bool isSafeWebUrl(String url) {
  final uri = Uri.tryParse(url);
  return uri != null &&
      (uri.scheme == 'http' || uri.scheme == 'https') &&
      uri.host.contains('.');
}

/// Opens a link in the external browser. Returns false if it was refused.
Future<bool> openWebLink(String url) async {
  if (!isSafeWebUrl(url)) return false;
  try {
    return await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
  } catch (_) {
    return false;
  }
}

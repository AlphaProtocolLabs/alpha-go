import 'package:url_launcher/url_launcher.dart';

/// Opens web links only. Member profiles and event data are user-supplied, so anything that is
/// not plain http(s) (intent:, file:, custom schemes) is ignored (audit L1).
Future<void> openWebLink(String? url) async {
  final u = Uri.tryParse((url ?? '').trim());
  if (u == null || !(u.scheme == 'https' || u.scheme == 'http') || u.host.isEmpty) return;
  await launchUrl(u, mode: LaunchMode.externalApplication);
}

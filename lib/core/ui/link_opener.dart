import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:url_launcher/url_launcher.dart';

part 'link_opener.g.dart';

/// Opens external links (notice attachments). Abstracted so tests never
/// launch a browser.
abstract interface class LinkOpener {
  /// Returns `false` when nothing could open the link.
  Future<bool> open(Uri uri);
}

class UrlLauncherLinkOpener implements LinkOpener {
  const UrlLauncherLinkOpener();

  @override
  Future<bool> open(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on Exception {
      return false;
    }
  }
}

@Riverpod(keepAlive: true)
LinkOpener linkOpener(Ref ref) => const UrlLauncherLinkOpener();

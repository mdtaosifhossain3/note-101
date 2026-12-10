import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n/locale_keys.g.dart';
import '../../../../core/theme/theme_context.dart';

/// Chip shown when a notice has a link (bonus). Shows the file name so the
/// student knows what opens before tapping.
class AttachmentChip extends StatelessWidget {
  const AttachmentChip({required this.url, required this.onOpen, super.key});

  final Uri url;
  final VoidCallback onOpen;

  String get _label {
    final segments = url.pathSegments.where((s) => s.isNotEmpty);
    return segments.isEmpty ? url.host : segments.last;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      label: '${context.tr(LocaleKeys.card_attachment)}: $_label',
      hint: context.tr(LocaleKeys.card_openAttachment),
      excludeSemantics: true,
      child: ActionChip(
        onPressed: onOpen,
        avatar: Icon(
          Icons.attach_file_rounded,
          size: 18,
          color: colors.primary,
        ),
        label: Text(_label, overflow: TextOverflow.ellipsis),
        labelStyle: context.textStyles.labelLarge?.copyWith(
          color: colors.primary,
        ),
        backgroundColor: colors.primaryContainer,
        side: BorderSide.none,
        tooltip: context.tr(LocaleKeys.card_openAttachment),
      ),
    );
  }
}

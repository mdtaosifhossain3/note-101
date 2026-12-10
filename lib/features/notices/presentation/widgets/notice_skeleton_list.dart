import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n/locale_keys.g.dart';
import '../../../../core/theme/theme_context.dart';

/// Loading state: placeholder rows shaped like notice cards, softly pulsing
/// (static when the system asks for reduced motion).
class NoticeSkeletonList extends StatefulWidget {
  const NoticeSkeletonList({super.key, this.rows = 6});

  final int rows;

  @override
  State<NoticeSkeletonList> createState() => _NoticeSkeletonListState();
}

class _NoticeSkeletonListState extends State<NoticeSkeletonList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
    lowerBound: 0.45,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _pulse.value = 1;
    } else if (!_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;

    return Semantics(
      label: context.tr(LocaleKeys.states_loadingLabel),
      liveRegion: true,
      child: ExcludeSemantics(
        child: FadeTransition(
          opacity: _pulse,
          child: ListView.separated(
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.all(spacing.lg),
            itemCount: widget.rows,
            separatorBuilder: (_, _) => SizedBox(height: spacing.sm),
            itemBuilder: (_, index) => _SkeletonRow(
              // Vary title widths a little so it reads as text, not bars.
              titleFactor: const [0.85, 0.7, 0.9, 0.6, 0.78, 0.66][index % 6],
            ),
          ),
        ),
      ),
    );
  }
}

class _SkeletonRow extends StatelessWidget {
  const _SkeletonRow({required this.titleFactor});

  final double titleFactor;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final color = context.noticeColors.skeleton;

    Widget bar(double widthFactor, double height) => FractionallySizedBox(
      widthFactor: widthFactor,
      alignment: Alignment.centerLeft,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(spacing.radiusSm),
        ),
      ),
    );

    return Padding(
      padding: EdgeInsets.symmetric(vertical: spacing.sm),
      child: Row(
        children: [
          Container(
            width: spacing.iconTile,
            height: spacing.iconTile,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(spacing.radiusMd),
            ),
          ),
          SizedBox(width: spacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                bar(titleFactor, 14),
                SizedBox(height: spacing.sm),
                bar(0.4, 10),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

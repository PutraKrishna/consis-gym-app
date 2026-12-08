import 'package:material_ui/material_ui.dart';

import '../core/app_colors.dart';
import '../core/dimens.dart';

/// One pulsing placeholder block. The pulse stops when the platform asks for
/// reduced motion.
class SkeletonBox extends StatefulWidget {
  const SkeletonBox({
    super.key,
    this.height = 16,
    this.width = double.infinity,
    this.radius = AppRadius.badge,
  });

  final double height;
  final double width;
  final double radius;

  @override
  State<SkeletonBox> createState() => _SkeletonBoxState();
}

class _SkeletonBoxState extends State<SkeletonBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppDurations.pulse,
  );

  @override
  void initState() {
    super.initState();
    _controller.repeat(reverse: true);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
      _controller.value = 0.5;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? child) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: Color.lerp(colors.surfaceAlt, colors.surfaceElevated, _controller.value),
            borderRadius: BorderRadius.circular(widget.radius),
          ),
        );
      },
    );
  }
}

/// Hero + three row placeholders matching Beranda's layout.
class SkeletonHome extends StatelessWidget {
  const SkeletonHome({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screen,
        AppSpacing.sm,
        AppSpacing.screen,
        AppSpacing.navClearance,
      ),
      children: <Widget>[
        const SkeletonBox(height: 12, width: 120),
        const SizedBox(height: AppSpacing.sm),
        const SkeletonBox(height: 34, width: 220),
        const SizedBox(height: AppSpacing.xl),
        const SkeletonBox(height: 190, radius: AppRadius.card),
        const SizedBox(height: AppSpacing.cardGap),
        const SkeletonBox(height: 62, radius: AppRadius.input),
        const SizedBox(height: AppSpacing.xxl),
        for (int i = 0; i < 3; i++) ...<Widget>[
          const SkeletonBox(height: 72, radius: AppRadius.card),
          const SizedBox(height: AppSpacing.sm),
        ],
      ],
    );
  }
}

/// Three row placeholders for list screens.
class SkeletonList extends StatelessWidget {
  const SkeletonList({super.key, this.rows = 4});

  final int rows;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.screen),
      child: Column(
        children: <Widget>[
          for (int i = 0; i < rows; i++) ...<Widget>[
            const SkeletonBox(height: 72, radius: AppRadius.card),
            const SizedBox(height: AppSpacing.sm),
          ],
        ],
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import 'package:notice_101/core/theme/notice_tokens.dart';

class SkeletonPulse extends StatefulWidget {
  const SkeletonPulse({super.key, required this.child});

  final Widget child;

  @override
  State<SkeletonPulse> createState() => _SkeletonPulseState();
}

class _SkeletonPulseState extends State<SkeletonPulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      _controller.stop();
      _controller.value = 1;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final opacity = reduceMotion
            ? 1.0
            : Tween<double>(
                begin: 0.6,
                end: 1,
              ).transform(Curves.easeInOut.transform(_controller.value));
        return Opacity(opacity: opacity, child: widget.child);
      },
    );
  }
}

class SkeletonList extends StatelessWidget {
  const SkeletonList({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return SkeletonPulse(
      child: Column(
        key: const ValueKey('skeleton_list'),
        children: List<Widget>.generate(5, (index) {
          return Padding(
            key: ValueKey('skeleton_row_$index'),
            padding: EdgeInsets.only(bottom: index == 4 ? 0 : tokens.spaceMd),
            child: const _SkeletonRow(),
          );
        }, growable: false),
      ),
    );
  }
}

class NoticeBodySkeleton extends StatelessWidget {
  const NoticeBodySkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return SkeletonPulse(
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Column(
            key: const ValueKey('notice_body_skeleton'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SkeletonBar(width: constraints.maxWidth * 0.94),
              SizedBox(height: tokens.spaceXs),
              _SkeletonBar(width: constraints.maxWidth * 0.94),
              SizedBox(height: tokens.spaceXs),
              _SkeletonBar(width: constraints.maxWidth * 0.6),
            ],
          );
        },
      ),
    );
  }
}

class _SkeletonBar extends StatelessWidget {
  const _SkeletonBar({required this.width});

  final double width;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return Container(
      width: width,
      height: 16,
      decoration: BoxDecoration(
        color: tokens.skeleton,
        borderRadius: BorderRadius.circular(tokens.barRadius),
      ),
    );
  }
}

class _SkeletonRow extends StatelessWidget {
  const _SkeletonRow();

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return SizedBox(
      height: tokens.skeletonTileSize,
      child: Row(
        children: [
          Container(
            key: const ValueKey('skeleton_tile'),
            width: tokens.skeletonTileSize,
            height: tokens.skeletonTileSize,
            decoration: BoxDecoration(
              color: tokens.skeleton,
              borderRadius: BorderRadius.circular(tokens.skeletonTileRadius),
            ),
          ),
          SizedBox(width: tokens.spaceLg),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 14),
                    Container(
                      key: const ValueKey('skeleton_bar_primary'),
                      width: constraints.maxWidth * 0.93,
                      height: 16,
                      decoration: BoxDecoration(
                        color: tokens.skeleton,
                        borderRadius: BorderRadius.circular(tokens.barRadius),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      key: const ValueKey('skeleton_bar_secondary'),
                      width: constraints.maxWidth * 0.56,
                      height: 16,
                      decoration: BoxDecoration(
                        color: tokens.skeleton,
                        borderRadius: BorderRadius.circular(tokens.barRadius),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

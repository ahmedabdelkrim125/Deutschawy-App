import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';

import '../const/app_text_styles.dart';
import '../theme/app_palette.dart';
import '../utils/responsive_extension.dart';

class AppSnackBar {
  AppSnackBar._();

  static OverlayEntry? _current;

  static void show(
    BuildContext context,
    String message, {
    Duration duration = const Duration(milliseconds: 2600),
  }) {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null || !context.mounted) return;

    _current?.remove();
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _TopSnack(
        message: message,
        duration: duration,
        onDismissed: () {
          if (_current == entry) _current = null;
          entry.remove();
        },
      ),
    );
    _current = entry;
    overlay.insert(entry);
  }
}

class _TopSnack extends StatefulWidget {
  const _TopSnack({
    required this.message,
    required this.duration,
    required this.onDismissed,
  });

  final String message;
  final Duration duration;
  final VoidCallback onDismissed;

  @override
  State<_TopSnack> createState() => _TopSnackState();
}

class _TopSnackState extends State<_TopSnack> with TickerProviderStateMixin {
  late final AnimationController _motionController;
  late final AnimationController _durationController;
  late final Animation<Offset> _slide;
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    _motionController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
      reverseDuration: const Duration(milliseconds: 220),
    );
    _durationController = AnimationController(
      vsync: this,
      duration: widget.duration,
    );
    _slide = Tween<Offset>(begin: const Offset(0, -1.4), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _motionController,
            curve: Curves.easeOutBack,
            reverseCurve: Curves.easeInCubic,
          ),
        );
    _motionController.forward();
    _durationController.forward().whenComplete(_close);
  }

  Future<void> _close() async {
    if (_closing || !mounted) return;
    _closing = true;
    _durationController.stop();
    await _motionController.reverse();
    if (mounted) widget.onDismissed();
  }

  @override
  void dispose() {
    _motionController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final radius = BorderRadius.circular(20.r);

    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 0),
          child: SlideTransition(
            position: _slide,
            child: FadeTransition(
              opacity: _motionController,
              child: GestureDetector(
                onTap: _close,
                onVerticalDragEnd: (details) {
                  if ((details.primaryVelocity ?? 0) < -120) _close();
                },
                child: Material(
                  color: Colors.transparent,
                  child: Container(
                    decoration: BoxDecoration(
                      color: palette.card,
                      borderRadius: radius,
                      border: Border.all(
                        color: palette.accent.withValues(alpha: .28),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: .12),
                          blurRadius: 24.r,
                          offset: Offset(0, 10.h),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: radius,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 14.w,
                              vertical: 13.h,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 42.r,
                                  height: 42.r,
                                  decoration: BoxDecoration(
                                    color: palette.accent.withValues(
                                      alpha: .10,
                                    ),
                                    borderRadius: BorderRadius.circular(14.r),
                                  ),
                                  child: Icon(
                                    SolarIconsOutline.bell,
                                    size: 22.r,
                                    color: palette.accent,
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: Text(
                                    widget.message,
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.menuItem(
                                      context,
                                    ).copyWith(height: 1.4),
                                  ),
                                ),
                                SizedBox(width: 4.w),
                                Icon(
                                  SolarIconsOutline.altArrowDown,
                                  size: 18.r,
                                  color: palette.textSecondary,
                                ),
                              ],
                            ),
                          ),
                          AnimatedBuilder(
                            animation: _durationController,
                            builder: (context, _) => Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: FractionallySizedBox(
                                widthFactor: 1 - _durationController.value,
                                child: Container(
                                  height: 3.h,
                                  color: palette.accent,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

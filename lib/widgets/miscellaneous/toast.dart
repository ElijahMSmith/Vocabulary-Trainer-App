import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:vocab_trainer_app/misc/colors.dart';

class Toast {
  static OverlayEntry? _activeEntry;

  static void success(String content, BuildContext context) {
    _show(
      content: content,
      context: context,
      icon: Icons.check_rounded,
      accentColor: ThemeColors.accentGreen(context),
    );
  }

  static void error(String content, BuildContext context) {
    _show(
      content: content,
      context: context,
      icon: Icons.close_rounded,
      accentColor: ThemeColors.accentRed(context),
    );
  }

  static void info(String content, BuildContext context) {
    _show(
      content: content,
      context: context,
      icon: Icons.info_outline_rounded,
      accentColor: ThemeColors.accentBlue(context),
    );
  }

  static void _show({
    required String content,
    required BuildContext context,
    required IconData icon,
    required Color accentColor,
  }) {
    _dismissActive();

    final overlayState = Overlay.maybeOf(context, rootOverlay: true);
    if (overlayState == null) return;

    final mediaQuery = MediaQuery.of(context);
    final bottomOffset = mediaQuery.viewInsets.bottom > 0
        ? mediaQuery.viewInsets.bottom + 14
        : mediaQuery.padding.bottom + 68;

    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (overlayContext) => _FloatingToast(
        message: content,
        icon: icon,
        accentColor: accentColor,
        bottomOffset: bottomOffset,
        onDismissed: () {
          if (_activeEntry == entry) {
            _activeEntry = null;
          }
          entry.remove();
        },
      ),
    );

    _activeEntry = entry;
    overlayState.insert(entry);
  }

  static void _dismissActive() {
    final existing = _activeEntry;
    if (existing != null) {
      _activeEntry = null;
      existing.remove();
    }
  }
}

class _FloatingToast extends StatefulWidget {
  final String message;
  final IconData icon;
  final Color accentColor;
  final double bottomOffset;
  final VoidCallback onDismissed;

  const _FloatingToast({
    required this.message,
    required this.icon,
    required this.accentColor,
    required this.bottomOffset,
    required this.onDismissed,
  });

  @override
  State<_FloatingToast> createState() => _FloatingToastState();
}

class _FloatingToastState extends State<_FloatingToast>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _slide;
  late final Animation<double> _fade;
  Timer? _autoDismissTimer;
  bool _dismissing = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 220),
      reverseDuration: const Duration(milliseconds: 180),
      vsync: this,
    );
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.35),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);

    _controller.forward();
    _autoDismissTimer = Timer(const Duration(milliseconds: 2600), _dismiss);
  }

  void _dismiss() {
    if (_dismissing || !mounted) return;
    _dismissing = true;
    _autoDismissTimer?.cancel();
    _controller.reverse().whenComplete(() {
      if (mounted) widget.onDismissed();
    });
  }

  @override
  void dispose() {
    _autoDismissTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeColors.isDark(context);
    final surface = ThemeColors.elevated(context);
    final border = ThemeColors.border(context, 0.14);
    final fg = ThemeColors.onSurface(context);
    final muted = ThemeColors.muted(context);

    return Positioned(
      left: 14,
      right: 14,
      bottom: widget.bottomOffset,
      child: Material(
        type: MaterialType.transparency,
        child: FadeTransition(
          opacity: _fade,
          child: SlideTransition(
            position: _slide,
            child: Container(
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: border),
                boxShadow: [
                  BoxShadow(
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                    color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.14),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      width: 3.5,
                      color: widget.accentColor,
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 11,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              width: 26,
                              height: 26,
                              decoration: BoxDecoration(
                                color: widget.accentColor.withValues(
                                  alpha: isDark ? 0.18 : 0.12,
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              alignment: Alignment.center,
                              child: Icon(
                                widget.icon,
                                size: 15,
                                color: widget.accentColor,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                widget.message,
                                softWrap: true,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w500,
                                  height: 1.3,
                                  color: fg,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            InkWell(
                              borderRadius: BorderRadius.circular(999),
                              onTap: _dismiss,
                              child: Padding(
                                padding: const EdgeInsets.all(4),
                                child: Icon(
                                  Icons.close_rounded,
                                  size: 16,
                                  color: muted,
                                ),
                              ),
                            ),
                          ],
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
    );
  }
}

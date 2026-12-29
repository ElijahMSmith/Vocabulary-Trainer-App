import 'package:material_ui/material_ui.dart';
import 'package:vocab_trainer_app/misc/colors.dart';

// ignore: must_be_immutable
class ConfirmationDialogue extends StatefulWidget {
  final String title;
  final String bodyText;
  final VoidCallback onConfirm;
  final bool hasWrittenConfirmation;
  final bool friendly;
  OverlayEntry? overlayRef;

  ConfirmationDialogue({
    super.key,
    this.title = "Are You Sure?",
    this.bodyText = "This action is irreversible!",
    this.friendly = false,
    this.hasWrittenConfirmation = false,
    required this.onConfirm,
  });

  void show(BuildContext context) {
    OverlayState overlayState = Overlay.of(context);
    overlayRef = OverlayEntry(
      builder: (context) {
        return SafeArea(child: this);
      },
    );
    overlayState.insert(overlayRef!);
  }

  void dismissOverlay() {
    if (overlayRef != null) {
      overlayRef!.remove();
      overlayRef = null;
    }
  }

  @override
  State<ConfirmationDialogue> createState() => _ConfirmationDialogueState();
}

class _ConfirmationDialogueState extends State<ConfirmationDialogue>
    with TickerProviderStateMixin {
  final TextEditingController _confirmController = TextEditingController();
  bool confirmButtonEnabled = true;

  late AnimationController _opacityAnimationController;
  late Animation<double> _opacityAnimation;

  late AnimationController _confirmAnimationController;
  late Animation<Color?> _confirmAnimation;

  late Color buttonColor;

  @override
  void initState() {
    buttonColor = widget.friendly ? ThemeColors.blue : ThemeColors.red;

    _opacityAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );

    _opacityAnimation =
        Tween(begin: 0.0, end: 1.0).animate(_opacityAnimationController);
    _opacityAnimationController.forward();

    if (widget.hasWrittenConfirmation) {
      confirmButtonEnabled = shouldConfirmBeEnabled("");

      _confirmAnimationController = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 250),
      );

      _confirmAnimation = ColorTween(
        begin: buttonColor.withValues(alpha: .45),
        end: buttonColor.withValues(alpha: 1),
      ).animate(_confirmAnimationController);

      _confirmController.addListener(() {
        setState(() {
          bool newVal = shouldConfirmBeEnabled(_confirmController.value.text);

          if (!confirmButtonEnabled && newVal) {
            _confirmAnimationController.forward();
          } else if (confirmButtonEnabled && !newVal) {
            _confirmAnimationController.reverse();
          }

          confirmButtonEnabled = newVal;
        });
      });
    }

    super.initState();
  }

  @override
  void dispose() {
    _opacityAnimationController.dispose();

    if (widget.hasWrittenConfirmation) {
      _confirmAnimationController.dispose();
      _confirmController.dispose();
    }

    super.dispose();
  }

  bool shouldConfirmBeEnabled(String newText) {
    return !widget.hasWrittenConfirmation || newText.toUpperCase() == "CONFIRM";
  }

  Widget _confirmButton(bool enabled, Color? backgroundColor) {
    return TextButton(
      onPressed: enabled
          ? () {
              _opacityAnimationController.reverse().whenComplete(() {
                widget.overlayRef?.remove();
                widget.onConfirm();
              });
            }
          : null,
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 12),
        backgroundColor: backgroundColor ?? buttonColor,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(11),
        ),
      ),
      child: const Text(
        "CONFIRM",
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final onSurface = ThemeColors.onSurface(context);
    final muted = ThemeColors.muted(context);
    final isDark = ThemeColors.isDark(context);
    final dangerColor = ThemeColors.accentRed(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: FadeTransition(
        opacity: _opacityAnimation,
        child: Stack(
          children: [
            ModalBarrier(
              color: Colors.black.withValues(alpha: isDark ? 0.68 : 0.42),
              dismissible: true,
              onDismiss: () {
                _opacityAnimationController
                    .reverse()
                    .whenComplete(() => widget.overlayRef?.remove());
              },
            ),
            Center(
              child: Container(
                width: MediaQuery.of(context).size.width * .84,
                constraints: const BoxConstraints(maxWidth: 360),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  color: ThemeColors.elevated(context),
                  border: Border.all(
                    color: widget.friendly
                        ? ThemeColors.border(context, 0.14)
                        : dangerColor.withValues(alpha: 0.42),
                  ),
                  boxShadow: [
                    BoxShadow(
                      blurRadius: 28,
                      offset: const Offset(0, 10),
                      color: Colors.black
                          .withValues(alpha: isDark ? 0.55 : 0.20),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      widget.title,
                      style: TextStyle(
                        color: onSurface,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.bodyText,
                      style: TextStyle(
                        color: muted,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w400,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    if (widget.hasWrittenConfirmation) ...[
                      TextField(
                        controller: _confirmController,
                        decoration: InputDecoration(
                          isDense: true,
                          filled: true,
                          fillColor: ThemeColors.inputFill(context),
                          hintText: "CONFIRM",
                          hintStyle: TextStyle(
                            color: ThemeColors.hint(context),
                            fontWeight: FontWeight.w500,
                            fontSize: 15,
                          ),
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 11),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(
                              color: ThemeColors.border(context, 0.16),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(
                              color: widget.friendly
                                  ? ThemeColors.accentBlue(context)
                                  : dangerColor,
                              width: 1.4,
                            ),
                          ),
                        ),
                        style: TextStyle(
                          color: onSurface,
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 14),
                      AnimatedBuilder(
                        animation: _confirmAnimation,
                        builder: (context, child) => _confirmButton(
                          confirmButtonEnabled,
                          _confirmAnimation.value,
                        ),
                      ),
                    ] else
                      _confirmButton(confirmButtonEnabled, buttonColor),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

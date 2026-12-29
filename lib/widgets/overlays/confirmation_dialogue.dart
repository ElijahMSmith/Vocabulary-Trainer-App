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
        duration: const Duration(milliseconds: 300),
      );

      _confirmAnimation = ColorTween(
              begin: buttonColor.withValues(alpha: .6),
              end: buttonColor.withValues(alpha: 1))
          .animate(_confirmAnimationController);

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

  Widget textButtonWidget(bool enabled, Color? backgroundColor) {
    return TextButton(
      onPressed: confirmButtonEnabled
          ? () {
              _opacityAnimationController.reverse().whenComplete(() {
                widget.overlayRef?.remove();
                widget.onConfirm();
              });
            }
          : null,
      style: ButtonStyle(
        padding: WidgetStateProperty.all(const EdgeInsets.all(12)),
        backgroundColor:
            WidgetStateProperty.all(backgroundColor ?? ThemeColors.blue),
        shape: WidgetStateProperty.all<RoundedRectangleBorder>(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      child: const Text(
        "CONFIRM",
        style: TextStyle(
          color: ThemeColors.primary,
          fontSize: 22,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final onSurface = ThemeColors.onSurface(context);
    final isDark = ThemeColors.isDark(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: FadeTransition(
        opacity: _opacityAnimation,
        child: Stack(
          children: [
            ModalBarrier(
              color: Colors.black.withValues(alpha: .6),
              dismissible: true,
              onDismiss: () {
                _opacityAnimationController
                    .reverse()
                    .whenComplete(() => widget.overlayRef?.remove());
              },
            ),
            Center(
              child: Container(
                width: MediaQuery.of(context).size.width * .85,
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.all(
                    Radius.circular(30),
                  ),
                  color: ThemeColors.elevated(context),
                  border:
                      isDark ? Border.all(color: ThemeColors.darkBorder) : null,
                ),
                padding:
                    const EdgeInsets.symmetric(vertical: 30, horizontal: 30),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.title,
                      style: TextStyle(
                        color: onSurface,
                        fontSize: 38,
                        fontWeight: FontWeight.w700,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 25),
                    Text(
                      widget.bodyText,
                      style: TextStyle(
                        color: onSurface,
                        fontSize: 22,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 25),
                    if (widget.hasWrittenConfirmation) ...[
                      TextField(
                        controller: _confirmController,
                        decoration: InputDecoration(
                          hintText: "CONFIRM",
                          hintStyle: TextStyle(
                            color: ThemeColors.hint(context),
                            fontWeight: FontWeight.w500,
                            fontSize: 20,
                          ),
                          enabledBorder: UnderlineInputBorder(
                            borderSide: BorderSide(
                              color: ThemeColors.border(context, 0.45),
                            ),
                          ),
                          focusedBorder: UnderlineInputBorder(
                            borderSide: BorderSide(
                              color: ThemeColors.accentPurple(context),
                              width: 1.5,
                            ),
                          ),
                        ),
                        style: TextStyle(
                          color: onSurface,
                          fontWeight: FontWeight.w500,
                          fontSize: 20,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 25),
                      AnimatedBuilder(
                        animation: _confirmAnimation,
                        builder: (context, child) => textButtonWidget(
                            confirmButtonEnabled, _confirmAnimation.value),
                      ),
                    ],
                    if (!widget.hasWrittenConfirmation) ...[
                      textButtonWidget(confirmButtonEnabled, buttonColor),
                    ],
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

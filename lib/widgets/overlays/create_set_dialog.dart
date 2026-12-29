import 'package:material_ui/material_ui.dart';
import 'package:vocab_trainer_app/misc/colors.dart';

Future<String?> showSetNameDialog(
  BuildContext context, {
  String title = 'Create New Set',
  String confirmLabel = 'Create',
  String initialValue = '',
}) {
  return showDialog<String>(
    context: context,
    builder: (dialogContext) => _SetNameDialog(
      title: title,
      confirmLabel: confirmLabel,
      initialValue: initialValue,
    ),
  );
}

class _SetNameDialog extends StatefulWidget {
  final String title;
  final String confirmLabel;
  final String initialValue;

  const _SetNameDialog({
    required this.title,
    required this.confirmLabel,
    required this.initialValue,
  });

  @override
  State<_SetNameDialog> createState() => _SetNameDialogState();
}

class _SetNameDialogState extends State<_SetNameDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final trimmed = _controller.text.trim();
    if (trimmed.isNotEmpty) {
      Navigator.pop(context, trimmed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = ThemeColors.accentPurple(context);
    return AlertDialog(
      backgroundColor: ThemeColors.background(context),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(
        widget.title,
        style: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w500,
          color: ThemeColors.onSurface(context),
        ),
      ),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        style: TextStyle(color: ThemeColors.onSurface(context)),
        decoration: InputDecoration(
          hintText: 'e.g., Ch. 4 Travel',
          hintStyle: TextStyle(color: ThemeColors.muted(context)),
          filled: true,
          fillColor: ThemeColors.surface(context),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: accent.withValues(alpha: 0.4)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: accent, width: 1.5),
          ),
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            'Cancel',
            style: TextStyle(color: ThemeColors.onSurface(context)),
          ),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: accent,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(50),
            ),
          ),
          onPressed: _submit,
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}

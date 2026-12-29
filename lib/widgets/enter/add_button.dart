import 'package:material_ui/material_ui.dart';
import 'package:vocab_trainer_app/misc/colors.dart';

class AddButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String text;

  const AddButton({super.key, required this.onPressed, required this.text});

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: ButtonStyle(
        padding: WidgetStateProperty.all(
            const EdgeInsets.symmetric(vertical: 10, horizontal: 40)),
        backgroundColor: WidgetStateProperty.all(ThemeColors.accentPurple(context)),
        shape: WidgetStateProperty.all<RoundedRectangleBorder>(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(5),
          ),
        ),
      ),
      child: Text(
        text,
        style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: ThemeColors.primary),
      ),
    );
  }
}

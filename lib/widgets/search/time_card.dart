import 'package:material_ui/material_ui.dart';
import 'package:vocab_trainer_app/misc/colors.dart';

class TimeCard extends StatelessWidget {
  final String headerText;
  final String insideText;
  final String trailingText;
  final double aspectRatio;

  const TimeCard(this.headerText, this.insideText, this.trailingText,
      {super.key, required this.aspectRatio});

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeColors.isDark(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 0, horizontal: 10),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            headerText,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w300,
              color: ThemeColors.muted(context),
            ),
          ),
          Expanded(
            child: AspectRatio(
              aspectRatio: aspectRatio,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: ThemeColors.border(context, 0.2),
                    width: isDark ? 1.0 : .5,
                    strokeAlign: BorderSide.strokeAlignCenter,
                  ),
                  color: ThemeColors.surface(context),
                ),
                child: Center(
                  child: Text(
                    insideText,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w500,
                      color: ThemeColors.onSurface(context),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Text(
            trailingText,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w300,
              color: ThemeColors.muted(context),
            ),
          )
        ],
      ),
    );
  }
}

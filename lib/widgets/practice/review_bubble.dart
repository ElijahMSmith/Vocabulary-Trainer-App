import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:vocab_trainer_app/misc/colors.dart';
import 'package:vocab_trainer_app/misc/util.dart';

class ReviewBubble extends StatelessWidget {
  final int termCount;
  final VoidCallback onPress;

  const ReviewBubble({
    super.key,
    required this.termCount,
    required this.onPress,
  });

  Widget buildReviewButton(BuildContext context) {
    final isDark = ThemeColors.isDark(context);
    return TextButton.icon(
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        backgroundColor: isDark ? ThemeColors.darkSurface : ThemeColors.primary,
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
        ),
      ),
      onPressed: onPress,
      icon: Icon(
        Icons.arrow_circle_right_outlined,
        size: 18,
        color: ThemeColors.accentPurple(context),
      ),
      label: Text(
        "Practice",
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: ThemeColors.onSurface(context),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: ThemeColors.secondary,
        borderRadius: const BorderRadius.all(Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            blurRadius: 4,
            offset: const Offset(0, 3),
            color: Colors.black.withValues(alpha: .18),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 22),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  termCount > 0
                      ? "Review $termCount ${makePluralIfNeeded("Term", termCount)}!"
                      : "No Pending Terms!",
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  termCount > 0 ? "You got this." : "Nice work.",
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w300,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                termCount > 0
                    ? buildReviewButton(context)
                    : const Text(
                        "See You Tomorrow!",
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                        ),
                      ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SvgPicture.asset(
            "assets/icons/brain.svg",
            width: 78,
            height: 78,
          ),
        ],
      ),
    );
  }
}

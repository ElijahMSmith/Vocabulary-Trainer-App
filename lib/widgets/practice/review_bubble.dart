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

  Widget _buildReviewButton(BuildContext context) {
    final isDark = ThemeColors.isDark(context);
    return TextButton.icon(
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        backgroundColor: isDark ? ThemeColors.darkSurface : ThemeColors.primary,
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
        ),
      ),
      onPressed: onPress,
      icon: Icon(
        Icons.play_arrow_rounded,
        size: 18,
        color: ThemeColors.accentPurple(context),
      ),
      label: Text(
        "Practice Now",
        style: TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
          color: ThemeColors.onSurface(context),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeColors.isDark(context);
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? const [Color(0xFF6E62CC), Color(0xFF5B4FC0)]
              : const [Color(0xFF675BC3), Color(0xFF574BB4)],
        ),
        borderRadius: const BorderRadius.all(Radius.circular(20)),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                  color: ThemeColors.secondary.withValues(alpha: 0.24),
                ),
              ],
      ),
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 18),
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
                      : "All Caught Up!",
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  termCount > 0
                      ? "Scheduled for today."
                      : "Nice work — nothing due right now.",
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
                const SizedBox(height: 12),
                termCount > 0
                    ? _buildReviewButton(context)
                    : const Text(
                        "See You Tomorrow!",
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(18),
            ),
            padding: const EdgeInsets.all(10),
            child: SvgPicture.asset(
              "assets/icons/brain.svg",
            ),
          ),
        ],
      ),
    );
  }
}

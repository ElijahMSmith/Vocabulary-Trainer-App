import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:vocab_trainer_app/misc/colors.dart';
import 'package:vocab_trainer_app/models/term.dart';

class SessionSummary extends StatelessWidget {
  final int correctCount;
  final int missedCount;
  final int overriddenCount;
  final List<Term> missedTerms;
  final String Function(int setId) getSetName;
  final VoidCallback onPracticeMissed;
  final VoidCallback onDone;

  const SessionSummary({
    super.key,
    required this.correctCount,
    required this.missedCount,
    required this.overriddenCount,
    required this.missedTerms,
    required this.getSetName,
    required this.onPracticeMissed,
    required this.onDone,
  });

  @override
  Widget build(BuildContext context) {
    final total = correctCount + missedCount;
    final accuracy = total == 0 ? 0.0 : correctCount / total;
    final percent = (accuracy * 100).round();

    final onSurface = ThemeColors.onSurface(context);
    final muted = ThemeColors.muted(context);
    final surface = ThemeColors.surface(context);
    final border = ThemeColors.border(context, 0.14);
    final accent = ThemeColors.accentPurple(context);
    final blue = ThemeColors.accentBlue(context);
    final green = ThemeColors.accentGreen(context);
    final red = ThemeColors.accentRed(context);
    final isDark = ThemeColors.isDark(context);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: onDone,
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: surface,
                      shape: BoxShape.circle,
                      border: Border.all(color: border),
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.chevron_left_rounded,
                      color: onSurface,
                      size: 22,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Summary',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                      color: onSurface,
                    ),
                  ),
                ),
                InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: onDone,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: blue,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text(
                      'Done',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: SizedBox(
                        width: 136,
                        height: 136,
                        child: CustomPaint(
                          painter: _ScoreRingPainter(
                            accuracy: accuracy,
                            fillColor: green,
                            trackColor: isDark
                                ? ThemeColors.darkBorder
                                : ThemeColors.black.withValues(alpha: 0.1),
                          ),
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '$percent%',
                                  style: TextStyle(
                                    fontSize: 32,
                                    fontWeight: FontWeight.w700,
                                    color: onSurface,
                                    height: 1.0,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '$correctCount / $total',
                                  style: TextStyle(fontSize: 13, color: muted),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: _StatTile(
                            value: '$correctCount',
                            label: 'Correct',
                            color: green,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _StatTile(
                            value: '$missedCount',
                            label: 'Missed',
                            color: red,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _StatTile(
                            value: '$overriddenCount',
                            label: 'Overridden',
                            color: accent,
                          ),
                        ),
                      ],
                    ),
                    if (missedTerms.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'MISSED TERMS (${missedTerms.length})',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.6,
                                color: muted,
                              ),
                            ),
                            const SizedBox(height: 10),
                            for (int i = 0; i < missedTerms.length; i++) ...[
                              Builder(
                                builder: (context) {
                                  final term = missedTerms[i];
                                  final setName = term.setIds.isNotEmpty
                                      ? getSetName(term.setIds.first)
                                      : '';
                                  return Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          '${term.term.item} · ${term.definition.item}',
                                          style: TextStyle(
                                            fontSize: 14.5,
                                            color: onSurface,
                                          ),
                                        ),
                                      ),
                                      if (setName.isNotEmpty) ...[
                                        const SizedBox(width: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: blue.withValues(
                                              alpha: isDark ? 0.16 : 0.10,
                                            ),
                                            borderRadius:
                                                BorderRadius.circular(999),
                                          ),
                                          child: Text(
                                            setName,
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: blue,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  );
                                },
                              ),
                              if (i < missedTerms.length - 1)
                                Divider(
                                  height: 16,
                                  color: ThemeColors.border(context, 0.08),
                                ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: onPracticeMissed,
                        style: OutlinedButton.styleFrom(
                          backgroundColor: accent.withValues(
                            alpha: isDark ? 0.16 : 0.10,
                          ),
                          foregroundColor: accent,
                          side: BorderSide(
                            color: accent.withValues(alpha: 0.45),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                        child: Text(
                          'Practice ${missedTerms.length} Missed ${missedTerms.length == 1 ? "Term" : "Terms"}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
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

class _StatTile extends StatelessWidget {
  final String value;
  final String label;
  final Color color;

  const _StatTile({
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
      decoration: BoxDecoration(
        color: ThemeColors.surface(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: ThemeColors.border(context, 0.14),
        ),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: color,
              height: 1.05,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: ThemeColors.muted(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScoreRingPainter extends CustomPainter {
  final double accuracy;
  final Color fillColor;
  final Color trackColor;

  const _ScoreRingPainter({
    required this.accuracy,
    required this.fillColor,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 13.0;
    final rect = Rect.fromLTWH(
      strokeWidth / 2,
      strokeWidth / 2,
      size.width - strokeWidth,
      size.height - strokeWidth,
    );

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final fillPaint = Paint()
      ..color = fillColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, 0, math.pi * 2, false, trackPaint);
    canvas.drawArc(
      rect,
      -math.pi / 2,
      math.pi * 2 * accuracy.clamp(0.0, 1.0),
      false,
      fillPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ScoreRingPainter oldDelegate) {
    return oldDelegate.accuracy != accuracy ||
        oldDelegate.fillColor != fillColor ||
        oldDelegate.trackColor != trackColor;
  }
}

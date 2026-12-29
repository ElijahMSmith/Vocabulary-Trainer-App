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
    final border = ThemeColors.border(context, 0.16);
    final accent = ThemeColors.accentPurple(context);
    final blue = ThemeColors.accentBlue(context);
    final green = ThemeColors.accentGreen(context);
    final red = ThemeColors.accentRed(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 8),
          Text(
            'Nice Work!',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w600,
              color: onSurface,
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: SizedBox(
              width: 148,
              height: 148,
              child: CustomPaint(
                painter: _ScoreRingPainter(
                  accuracy: accuracy,
                  fillColor: green,
                  trackColor: ThemeColors.isDark(context)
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
                          fontSize: 34,
                          fontWeight: FontWeight.w600,
                          color: onSurface,
                          height: 1.0,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$correctCount / $total',
                        style: TextStyle(
                          fontSize: 14,
                          color: muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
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
          const SizedBox(height: 18),
          if (missedTerms.isNotEmpty) ...[
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'MISSED TERMS (${missedTerms.length})',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.6,
                        color: muted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: ListView.separated(
                        itemCount: missedTerms.length,
                        separatorBuilder: (_, __) => Divider(
                          height: 12,
                          color: ThemeColors.border(context, 0.08),
                        ),
                        itemBuilder: (context, index) {
                          final term = missedTerms[index];
                          final setName = term.setIds.isNotEmpty
                              ? getSetName(term.setIds.first)
                              : '';
                          return Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${term.term.item} · ${term.definition.item}',
                                  style: TextStyle(
                                    fontSize: 15,
                                    color: onSurface,
                                  ),
                                ),
                              ),
                              if (setName.isNotEmpty)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: blue.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: blue.withValues(alpha: 0.4),
                                    ),
                                  ),
                                  child: Text(
                                    setName,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                      color: blue,
                                    ),
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            ElevatedButton(
              onPressed: onPracticeMissed,
              style: ElevatedButton.styleFrom(
                backgroundColor: accent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(50),
                ),
              ),
              child: Text(
                'Practice Missed Terms (${missedTerms.length})',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(height: 10),
          ] else
            const Spacer(),
          OutlinedButton(
            onPressed: onDone,
            style: OutlinedButton.styleFrom(
              foregroundColor: onSurface,
              backgroundColor: surface,
              padding: const EdgeInsets.symmetric(vertical: 14),
              side: BorderSide(
                color: ThemeColors.border(context, 0.2),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(50),
              ),
            ),
            child: const Text(
              'Back to Practice Home',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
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
              fontWeight: FontWeight.w600,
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
    const strokeWidth = 14.0;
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

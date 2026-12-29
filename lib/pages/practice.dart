import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:vocab_trainer_app/misc/colors.dart';
import 'package:vocab_trainer_app/models/term.dart';
import 'package:vocab_trainer_app/models/term_list.dart';
import 'package:vocab_trainer_app/pages/free_play_setup.dart';
import 'package:vocab_trainer_app/pages/manage_sets.dart';
import 'package:vocab_trainer_app/pages/review.dart';
import 'package:vocab_trainer_app/widgets/practice/review_bubble.dart';

class Practice extends StatefulWidget {
  const Practice({super.key});

  @override
  State<Practice> createState() => _PracticeState();
}

class _PracticeState extends State<Practice> {
  void startReviewing(List<Term> toReview) {
    if (toReview.isEmpty) return;
    Navigator.push<void>(
      context,
      MaterialPageRoute<void>(builder: (context) => Review(toReview)),
    );
  }

  void openFreePlay() {
    Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (context) => const FreePlaySetupPage(),
      ),
    );
  }

  void openManageSets() {
    Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (context) => const ManageSetsPage(),
      ),
    );
  }

  List<Term> getReviewableTerms(List<Term> termList) {
    return termList.where((term) => term.daysUntilNextCheck <= 0).toList();
  }

  Widget _statTile(BuildContext context, String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: ThemeColors.surface(context),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: ThemeColors.border(context, 0.14)),
          boxShadow: [
            BoxShadow(
              blurRadius: 6,
              offset: const Offset(0, 2),
              color: ThemeColors.shadow(context, 0.04),
            ),
          ],
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: ThemeColors.onSurface(context),
                height: 1.1,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: ThemeColors.muted(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fg = ThemeColors.onSurface(context);
    final muted = ThemeColors.muted(context);
    final surface = ThemeColors.surface(context);
    final border = ThemeColors.border(context, 0.14);
    final blue = ThemeColors.accentBlue(context);
    final purple = ThemeColors.accentPurple(context);
    final green = ThemeColors.accentGreen(context);
    final isDark = ThemeColors.isDark(context);

    return Consumer<TermListModel>(
      builder: (context, termModel, child) {
        final reviewableTerms = getReviewableTerms(termModel.terms);
        final reviewedCount = termModel.terms
            .where((t) =>
                t.successfulAttempts > 0 ||
                t.failedAttempts > 0 ||
                t.scheduleIndex > 0)
            .length;
        final previewSets = termModel.sets.take(4).toList();

        return Scaffold(
          backgroundColor: ThemeColors.background(context),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        "Today's Goal",
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.4,
                          color: fg,
                        ),
                      ),
                      Text(
                        "${termModel.terms.length} saved",
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: muted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  ReviewBubble(
                    termCount: reviewableTerms.length,
                    onPress: () => startReviewing(reviewableTerms),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _statTile(
                        context,
                        '${reviewableTerms.length}',
                        'Due Today',
                      ),
                      const SizedBox(width: 8),
                      _statTile(
                        context,
                        '${termModel.sets.length}',
                        'Sets',
                      ),
                      const SizedBox(width: 8),
                      _statTile(
                        context,
                        '$reviewedCount',
                        'Reviewed',
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Padding(
                    padding: const EdgeInsets.only(left: 2, bottom: 8),
                    child: Text(
                      "PRACTICE MODES",
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.7,
                        color: muted,
                      ),
                    ),
                  ),
                  InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: openFreePlay,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: border),
                        boxShadow: [
                          BoxShadow(
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                            color: ThemeColors.shadow(context, 0.04),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color:
                                  blue.withValues(alpha: isDark ? 0.16 : 0.10),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.shuffle_rounded,
                              color: blue,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Free Play",
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: fg,
                                  ),
                                ),
                                Text(
                                  "Mix one or more sets anytime",
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.chevron_right_rounded,
                            color: ThemeColors.hint(context),
                            size: 22,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: 2),
                        child: Text(
                          "YOUR SETS",
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.7,
                            color: muted,
                          ),
                        ),
                      ),
                      TextButton(
                        style: TextButton.styleFrom(
                          minimumSize: Size.zero,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: openManageSets,
                        child: Text(
                          termModel.sets.length > 4
                              ? "See All (${termModel.sets.length})"
                              : "Manage",
                          style: TextStyle(
                            color: blue,
                            fontWeight: FontWeight.w600,
                            fontSize: 12.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  if (previewSets.isEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 16,
                      ),
                      decoration: BoxDecoration(
                        color: surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: border),
                      ),
                      child: Text(
                        "No sets yet — tap Manage or add tags when entering words.",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13, color: muted),
                      ),
                    )
                  else
                    GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      itemCount: previewSets.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                        childAspectRatio: 2.45,
                      ),
                      itemBuilder: (context, index) {
                        final setItem = previewSets[index];
                        final count = termModel.getTermCountForSet(setItem.id);
                        final due = termModel.getDueCountForSet(setItem.id);
                        return InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: openFreePlay,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 9,
                            ),
                            decoration: BoxDecoration(
                              color: surface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: border),
                              boxShadow: [
                                BoxShadow(
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                  color: ThemeColors.shadow(context, 0.04),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  setItem.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: fg,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '$count ${count == 1 ? "term" : "terms"}',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: muted,
                                      ),
                                    ),
                                    Text(
                                      '$due due',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w600,
                                        color: due > 0 ? purple : green,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

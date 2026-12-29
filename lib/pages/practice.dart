import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:vocab_trainer_app/misc/colors.dart';
import 'package:vocab_trainer_app/models/term.dart';
import 'package:vocab_trainer_app/models/term_list.dart';
import 'package:vocab_trainer_app/pages/free_play_setup.dart';
import 'package:vocab_trainer_app/pages/manage_sets.dart';
import 'package:vocab_trainer_app/pages/review.dart';
import 'package:vocab_trainer_app/widgets/miscellaneous/app_bar.dart';
import 'package:vocab_trainer_app/widgets/practice/mode_button.dart';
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

  @override
  Widget build(BuildContext context) {
    final fg = ThemeColors.onSurface(context);
    final muted = ThemeColors.muted(context);
    final surface = ThemeColors.surface(context);
    final border = ThemeColors.border(context, 0.14);

    return Consumer<TermListModel>(
      builder: (context, termModel, child) {
        final reviewableTerms = getReviewableTerms(termModel.terms);
        final previewSets = termModel.sets.take(4).toList();

        return Scaffold(
          appBar: ThemedAppBar("Vocab Trainer"),
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  "What is",
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w400,
                    height: 1.05,
                    color: fg,
                  ),
                ),
                Text(
                  "Today's Goal?",
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w600,
                    height: 1.08,
                    color: fg,
                  ),
                ),
                const SizedBox(height: 14),
                ReviewBubble(
                  termCount: reviewableTerms.length,
                  onPress: () => startReviewing(reviewableTerms),
                ),
                const SizedBox(height: 16),
                Text(
                  "Free Play",
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: fg,
                  ),
                ),
                const SizedBox(height: 8),
                ModeButton(
                  iconData: Icons.shuffle_rounded,
                  bkgIconColor: ThemeColors.blue,
                  name: "Free Play",
                  tag: "Mix one or more sets",
                  onPress: openFreePlay,
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Your Sets",
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: fg,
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
                        style: const TextStyle(
                          color: ThemeColors.blue,
                          fontWeight: FontWeight.w500,
                          fontSize: 13.5,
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
                      vertical: 14,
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
                      childAspectRatio: 2.55,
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
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: border),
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
                              const SizedBox(height: 2),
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
                                      color: due > 0
                                          ? ThemeColors.accentPurple(context)
                                          : ThemeColors.green,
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
          backgroundColor: ThemeColors.background(context),
        );
      },
    );
  }
}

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
    double screenWidth = MediaQuery.of(context).size.width;
    return Consumer<TermListModel>(
      builder: (context, termModel, child) {
        final reviewableTerms = getReviewableTerms(termModel.terms);

        return Scaffold(
          appBar: ThemedAppBar("Vocab Trainer"),
          body: SingleChildScrollView(
            child: Center(
              child: SizedBox(
                width: screenWidth * .85,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 25),
                    const Text(
                      "What is",
                      style: TextStyle(
                        fontSize: 44,
                        fontWeight: FontWeight.w400,
                        height: 1.05,
                      ),
                    ),
                    const Text(
                      "Today's Goal?",
                      style: TextStyle(
                        fontSize: 44,
                        fontWeight: FontWeight.w600,
                        height: 1.08,
                      ),
                    ),
                    const SizedBox(height: 22),
                    ReviewBubble(
                      termCount: reviewableTerms.length,
                      onPress: () => startReviewing(reviewableTerms),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      "Free Play",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ModeButton(
                      iconData: Icons.shuffle_rounded,
                      bkgIconColor: ThemeColors.blue,
                      name: "Free Play",
                      tag: "Mix one or more sets",
                      onPress: openFreePlay,
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Your Sets",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        TextButton(
                          onPressed: openManageSets,
                          child: const Text(
                            "Manage",
                            style: TextStyle(
                              color: ThemeColors.blue,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (termModel.sets.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: ThemeColors.primary,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: ThemeColors.black.withValues(alpha: 0.14),
                          ),
                        ),
                        child: Text(
                          "No sets yet — tap Manage or add tags when entering new words.",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13.5,
                            color: ThemeColors.black.withValues(alpha: 0.55),
                          ),
                        ),
                      )
                    else
                      GridView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        itemCount: termModel.sets.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          childAspectRatio: 2.2,
                        ),
                        itemBuilder: (context, index) {
                          final setItem = termModel.sets[index];
                          final count =
                              termModel.getTermCountForSet(setItem.id);
                          final due = termModel.getDueCountForSet(setItem.id);
                          return InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: openFreePlay,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: ThemeColors.primary,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color:
                                      ThemeColors.black.withValues(alpha: 0.14),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    setItem.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: ThemeColors.black,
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
                                          fontSize: 12,
                                          color: ThemeColors.black
                                              .withValues(alpha: 0.55),
                                        ),
                                      ),
                                      Text(
                                        '$due due',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: due > 0
                                              ? ThemeColors.secondary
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
                    const SizedBox(height: 25),
                  ],
                ),
              ),
            ),
          ),
          backgroundColor: ThemeColors.background(context),
        );
      },
    );
  }
}

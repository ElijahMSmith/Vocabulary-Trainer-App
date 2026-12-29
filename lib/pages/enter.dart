import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:vocab_trainer_app/misc/colors.dart';
import 'package:vocab_trainer_app/misc/db_helper.dart';
import 'package:vocab_trainer_app/misc/shared_preferences_helper.dart';
import 'package:vocab_trainer_app/models/term_list.dart';
import 'package:vocab_trainer_app/models/term.dart';
import 'package:vocab_trainer_app/models/term_set.dart';
import 'package:vocab_trainer_app/widgets/enter/term_input_card.dart';
import 'package:vocab_trainer_app/widgets/miscellaneous/toast.dart';
import 'package:vocab_trainer_app/widgets/overlays/create_set_dialog.dart';

class Enter extends StatefulWidget {
  const Enter({super.key});

  @override
  State<Enter> createState() => _EnterState();
}

class _EnterState extends State<Enter> {
  final ScrollController _listScrollController = ScrollController();
  GlobalKey<AnimatedListState> listKey = GlobalKey<AnimatedListState>();

  final DBHelper db = DBHelper();
  final SPHelper sp = SPHelper();
  final int ANIM_DURATION = 350;
  final List<TermWithHint> _allTerms = [];
  final Set<int> _defaultSetIds = {};

  @override
  void initState() {
    super.initState();
    _createTerm();
  }

  @override
  void dispose() {
    _listScrollController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    List<Term> nonEmptyTerms = _allTerms
        .where((termWithHint) =>
            termWithHint.term.term.item.trim().isNotEmpty &&
            termWithHint.term.definition.item.trim().isNotEmpty)
        .map((termWithHint) => termWithHint.term)
        .toList();

    if (nonEmptyTerms.isEmpty) {
      Toast.error("No terms to add.", context);
      return;
    }

    await db.insertNewTerms(nonEmptyTerms);
    if (!mounted) return;
    Provider.of<TermListModel>(context, listen: false).addAll(nonEmptyTerms);
    Toast.success("Created terms.", context);

    setState(() {
      for (int i = _allTerms.length - 1; i >= 0; i--) {
        TermWithHint removed = _allTerms.removeAt(i);
        listKey.currentState?.removeItem(
          i,
          (context, animation) =>
              slidingItem(context, removed, i, animation, const []),
          duration: Duration(milliseconds: (ANIM_DURATION / 2).floor()),
        );
      }
    });
  }

  void _deleteTerm(TermWithHint data) {
    final index = _allTerms.indexOf(data);
    if (index == -1) return;
    final removed = _allTerms.removeAt(index);
    final sets = Provider.of<TermListModel>(context, listen: false).sets;
    listKey.currentState?.removeItem(
      index,
      (context, animation) =>
          slidingItem(context, removed, index, animation, sets),
      duration: Duration(milliseconds: (ANIM_DURATION / 2).floor()),
    );
    setState(() {});
  }

  void _createTerm() {
    Term newTerm = Term.blank();
    if (_allTerms.isNotEmpty) {
      TermWithHint last = _allTerms.last;
      newTerm.term.language = last.term.term.language;
      newTerm.definition.language = last.term.definition.language;
    } else {
      newTerm.term.language = sp.defaultTermLanguage;
      newTerm.definition.language = sp.defaultDefinitionLanguage;
    }
    newTerm.setIds = Set<int>.from(_defaultSetIds);

    HintOption hint = allHints.elementAt(Random().nextInt(allHints.length));
    _allTerms.add(TermWithHint(newTerm, hint));

    listKey.currentState?.insertItem(
      _allTerms.length - 1,
      duration: Duration(milliseconds: ANIM_DURATION),
    );
    setState(() {});
    Timer(
      Duration(milliseconds: ANIM_DURATION + 100),
      () {
        if (_listScrollController.hasClients) {
          _listScrollController.animateTo(
            _listScrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.ease,
          );
        }
      },
    );
  }

  Future<void> _createAndSelectSet(TermListModel model) async {
    final name = await showSetNameDialog(context);
    if (name == null || !mounted) return;
    final created = await model.createSet(name);
    if (!mounted) return;
    setState(() {
      _defaultSetIds.add(created.id);
      for (final item in _allTerms) {
        item.term.setIds.add(created.id);
      }
    });
  }

  Widget _buildBatchSetBar(TermListModel model) {
    final isDark = ThemeColors.isDark(context);
    final accent = ThemeColors.accentPurple(context);
    final surface = ThemeColors.surface(context);
    final onSurface = ThemeColors.onSurface(context);
    final border = ThemeColors.border(context, 0.14);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(14),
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
        children: [
          Text(
            'DEFAULT SET(S)',
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.7,
              color: ThemeColors.muted(context),
            ),
          ),
          const SizedBox(height: 7),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final setItem in model.sets)
                FilterChip(
                  label: Text(
                    setItem.name,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: _defaultSetIds.contains(setItem.id)
                          ? Colors.white
                          : onSurface,
                    ),
                  ),
                  selected: _defaultSetIds.contains(setItem.id),
                  showCheckmark: false,
                  selectedColor: accent,
                  backgroundColor: ThemeColors.elevated(context),
                  side: BorderSide(
                    color: _defaultSetIds.contains(setItem.id)
                        ? accent
                        : ThemeColors.border(context, 0.18),
                  ),
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _defaultSetIds.add(setItem.id);
                        for (final item in _allTerms) {
                          item.term.setIds.add(setItem.id);
                        }
                      } else {
                        _defaultSetIds.remove(setItem.id);
                        for (final item in _allTerms) {
                          item.term.setIds.remove(setItem.id);
                        }
                      }
                    });
                  },
                ),
              ActionChip(
                label: Text(
                  '+ New Set',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: accent,
                  ),
                ),
                backgroundColor: accent.withValues(alpha: isDark ? 0.16 : 0.10),
                side: BorderSide(color: accent.withValues(alpha: 0.45)),
                visualDensity: VisualDensity.compact,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                onPressed: () => _createAndSelectSet(model),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget slidingItem(
    BuildContext context,
    TermWithHint data,
    int index,
    Animation<double> animation,
    List<TermSet> sets,
  ) {
    final model = Provider.of<TermListModel>(context, listen: false);
    return SlideTransition(
      position: animation.drive(
        Tween<Offset>(
          begin: const Offset(-1, 0),
          end: const Offset(0, 0),
        ).chain(CurveTween(curve: Curves.easeOut)),
      ),
      child: TermInputCard(
        data,
        index: index,
        onDelete: _deleteTerm,
        availableSets: sets,
        onCreateSet: () => _createAndSelectSet(model),
        key: ObjectKey(data),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accent = ThemeColors.accentPurple(context);
    final isDark = ThemeColors.isDark(context);

    return Consumer<TermListModel>(
      builder: (context, model, child) {
        _defaultSetIds.removeWhere(
          (id) => !model.sets.any((s) => s.id == id),
        );
        return Scaffold(
          backgroundColor: ThemeColors.background(context),
          body: SafeArea(
            child: SingleChildScrollView(
              controller: _listScrollController,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        "Add Terms",
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.4,
                          color: ThemeColors.onSurface(context),
                        ),
                      ),
                      TextButton(
                        onPressed: _handleSubmit,
                        style: TextButton.styleFrom(
                          backgroundColor: accent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                        child: Text(
                          _allTerms.isEmpty
                              ? "Save"
                              : "Save (${_allTerms.length})",
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildBatchSetBar(model),
                  AnimatedList(
                    physics: const NeverScrollableScrollPhysics(),
                    key: listKey,
                    initialItemCount: _allTerms.length,
                    itemBuilder: (context, index, animation) {
                      return slidingItem(
                        context,
                        _allTerms[index],
                        index,
                        animation,
                        model.sets,
                      );
                    },
                    scrollDirection: Axis.vertical,
                    shrinkWrap: true,
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: _createTerm,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: isDark ? 0.14 : 0.08),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: accent.withValues(alpha: 0.45),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_rounded, color: accent, size: 19),
                          const SizedBox(width: 4),
                          Text(
                            "Add Another Term",
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: accent,
                            ),
                          ),
                        ],
                      ),
                    ),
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

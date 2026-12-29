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
import 'package:vocab_trainer_app/widgets/miscellaneous/app_bar.dart';
import 'package:vocab_trainer_app/widgets/enter/add_button.dart';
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
      Toast.error("No Terms to Add", context);
      return;
    }

    await db.insertNewTerms(nonEmptyTerms);
    if (!mounted) return;
    Provider.of<TermListModel>(context, listen: false).addAll(nonEmptyTerms);
    Toast.success("Created Terms!", context);

    setState(() {
      for (int i = _allTerms.length - 1; i >= 0; i--) {
        TermWithHint removed = _allTerms.removeAt(i);
        listKey.currentState?.removeItem(
          i,
          (context, animation) =>
              slidingItem(context, removed, animation, const []),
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
      (context, animation) => slidingItem(context, removed, animation, sets),
      duration: Duration(milliseconds: (ANIM_DURATION / 2).floor()),
    );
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
    final border = ThemeColors.border(context, 0.2);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(10, 10, 10, 0),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: border,
          width: isDark ? 1.0 : 0.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'ASSIGN NEW TERMS TO SET(S)',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.6,
              color: ThemeColors.muted(context),
            ),
          ),
          const SizedBox(height: 6),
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
                    color:
                        _defaultSetIds.contains(setItem.id) ? accent : border,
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
                    fontWeight: FontWeight.w500,
                    color: accent,
                  ),
                ),
                backgroundColor: accent.withValues(alpha: 0.12),
                side: BorderSide(
                  color: accent.withValues(alpha: 0.45),
                ),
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
    Animation<double> animation,
    List<TermSet> sets,
  ) {
    final model = Provider.of<TermListModel>(context, listen: false);
    return SlideTransition(
      position: animation.drive(
        Tween<Offset>(
          begin: const Offset(-1, 0),
          end: const Offset(0, 0),
        ).chain(
          CurveTween(curve: Curves.easeOut),
        ),
      ),
      child: TermInputCard(
        data,
        onDelete: _deleteTerm,
        availableSets: sets,
        onCreateSet: () => _createAndSelectSet(model),
        key: ObjectKey(data),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TermListModel>(
      builder: (context, model, child) {
        _defaultSetIds.removeWhere(
          (id) => !model.sets.any((s) => s.id == id),
        );
        return Scaffold(
          appBar: ThemedAppBar(
            "Add New Vocabulary",
            actionButton: IconButton(
              icon: Icon(
                Icons.check_rounded,
                color: ThemeColors.onSurface(context),
                size: 30,
              ),
              onPressed: _handleSubmit,
            ),
          ),
          body: SingleChildScrollView(
            controller: _listScrollController,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _buildBatchSetBar(model),
                AnimatedList(
                  physics: const NeverScrollableScrollPhysics(),
                  key: listKey,
                  initialItemCount: _allTerms.length,
                  itemBuilder: (context, index, animation) {
                    return slidingItem(
                      context,
                      _allTerms[index],
                      animation,
                      model.sets,
                    );
                  },
                  scrollDirection: Axis.vertical,
                  shrinkWrap: true,
                ),
                const SizedBox(height: 20),
                AddButton(onPressed: _createTerm, text: "New Term"),
                const SizedBox(height: 20),
              ],
            ),
          ),
          backgroundColor: ThemeColors.background(context),
        );
      },
    );
  }
}

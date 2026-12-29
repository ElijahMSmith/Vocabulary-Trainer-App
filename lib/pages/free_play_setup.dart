import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:vocab_trainer_app/misc/colors.dart';
import 'package:vocab_trainer_app/models/review_options.dart';
import 'package:vocab_trainer_app/models/term.dart';
import 'package:vocab_trainer_app/models/term_list.dart';
import 'package:vocab_trainer_app/models/term_set.dart';
import 'package:vocab_trainer_app/pages/review.dart';

class FreePlaySetupPage extends StatefulWidget {
  const FreePlaySetupPage({super.key});

  @override
  State<FreePlaySetupPage> createState() => _FreePlaySetupPageState();
}

class _FreePlaySetupPageState extends State<FreePlaySetupPage> {
  final Set<int> _selectedSetIds = {};
  final TextEditingController _countController =
      TextEditingController(text: '20');
  PromptDirection _direction = PromptDirection.termToDef;
  String? _languageFilter; // null = All languages
  int _step = 0; // 0 = Select Sets, 1 = Session Settings
  bool _initializedSelection = false;

  @override
  void dispose() {
    _countController.dispose();
    super.dispose();
  }

  List<Term> _poolFor(TermListModel model) {
    if (model.sets.isEmpty) return List<Term>.from(model.terms);
    return model.getTermsForSets(_selectedSetIds);
  }

  List<String> _allLanguages(TermListModel model) {
    final langs = <String>{};
    for (final setItem in model.sets) {
      langs.addAll(model.getLanguagesForSet(setItem.id));
    }
    final list = langs.toList()..sort();
    return list;
  }

  int _setCountForLanguage(TermListModel model, String lang) {
    return model.sets
        .where((s) => model.getLanguagesForSet(s.id).contains(lang))
        .length;
  }

  List<TermSet> _visibleSets(TermListModel model) {
    if (_languageFilter == null) return model.sets;
    return model.sets
        .where((s) => model.getLanguagesForSet(s.id).contains(_languageFilter))
        .toList();
  }

  Set<String> _languagesForPool(List<Term> pool) {
    final langs = <String>{};
    for (final term in pool) {
      langs.add(term.term.language);
      langs.add(term.definition.language);
    }
    return langs;
  }

  Widget _buildDirectionSegment(String label, PromptDirection value) {
    final selected = _direction == value;
    final isDark = ThemeColors.isDark(context);
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _direction = value),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: selected
                ? ThemeColors.elevated(context)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            boxShadow: selected && !isDark
                ? [
                    BoxShadow(
                      blurRadius: 3,
                      color: Colors.black.withValues(alpha: 0.08),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              color: selected
                  ? ThemeColors.accentPurple(context)
                  : ThemeColors.muted(context, 0.65),
            ),
          ),
        ),
      ),
    );
  }

  void _startSession(List<Term> pool) {
    if (pool.isEmpty) return;
    final shuffled = List<Term>.from(pool)..shuffle();
    final parsed = int.tryParse(_countController.text) ?? shuffled.length;
    final count = parsed.clamp(1, shuffled.length);

    Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (context) => Review(
          shuffled.take(count).toList(),
          mode: ReviewMode.freePlay,
          direction: _direction,
          skipReadyCheck: true,
        ),
      ),
    );
  }

  Widget _header({
    required String title,
    required String actionLabel,
    required Color actionColor,
    required VoidCallback? onAction,
    required VoidCallback onBack,
  }) {
    final surface = ThemeColors.surface(context);
    final fg = ThemeColors.onSurface(context);
    final border = ThemeColors.border(context, 0.14);
    final enabled = onAction != null;

    return Row(
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onBack,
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
              color: fg,
              size: 22,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.3,
              color: fg,
            ),
          ),
        ),
        InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onAction,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              color: enabled
                  ? actionColor
                  : ThemeColors.border(context, 0.16),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              actionLabel,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: enabled ? Colors.white : ThemeColors.hint(context),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _stepBar() {
    final accent = ThemeColors.accentPurple(context);
    final border = ThemeColors.border(context, 0.18);
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 3,
            decoration: BoxDecoration(
              color: accent,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Container(
            height: 3,
            decoration: BoxDecoration(
              color: _step >= 1 ? accent : border,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLanguageChips(TermListModel model, List<String> allLangs) {
    final blue = ThemeColors.accentBlue(context);
    final surface = ThemeColors.surface(context);
    final border = ThemeColors.border(context, 0.14);
    final muted = ThemeColors.muted(context);

    Widget chip(String label, String? value) {
      final active = _languageFilter == value;
      return Padding(
        padding: const EdgeInsets.only(right: 6),
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: () => setState(() => _languageFilter = value),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: active ? blue : surface,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: active ? blue : border),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                color: active ? Colors.white : muted,
              ),
            ),
          ),
        ),
      );
    }

    return SizedBox(
      height: 32,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          chip('All', null),
          for (final lang in allLangs)
            chip('$lang (${_setCountForLanguage(model, lang)})', lang),
        ],
      ),
    );
  }

  Widget _buildStepOne(TermListModel model, List<Term> pool) {
    final isDark = ThemeColors.isDark(context);
    final accent = ThemeColors.accentPurple(context);
    final blue = ThemeColors.accentBlue(context);
    final surface = ThemeColors.surface(context);
    final onSurface = ThemeColors.onSurface(context);
    final muted = ThemeColors.muted(context);
    final border = ThemeColors.border(context, 0.14);

    final allLangs = _allLanguages(model);
    if (_languageFilter != null && !allLangs.contains(_languageFilter)) {
      _languageFilter = null;
    }
    final shownSets = _visibleSets(model);
    final allShownSelected = shownSets.isNotEmpty &&
        shownSets.every((s) => _selectedSetIds.contains(s.id));
    final selectedCount = model.sets.isEmpty ? 0 : _selectedSetIds.length;
    final poolLangCount = _languagesForPool(pool).length;
    final canProceed = model.sets.isEmpty ? pool.isNotEmpty : selectedCount > 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _header(
          title: 'Select Sets',
          actionLabel: 'Next →',
          actionColor: accent,
          onAction: canProceed ? () => setState(() => _step = 1) : null,
          onBack: () => Navigator.pop(context),
        ),
        const SizedBox(height: 10),
        _stepBar(),
        const SizedBox(height: 14),
        if (model.sets.isNotEmpty) ...[
          if (allLangs.length > 1) ...[
            _buildLanguageChips(model, allLangs),
            const SizedBox(height: 12),
          ],
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  '$selectedCount ${selectedCount == 1 ? "set" : "sets"} · $poolLangCount ${poolLangCount == 1 ? "lang" : "langs"} · ${pool.length} ${pool.length == 1 ? "term" : "terms"}'
                      .toUpperCase(),
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.55,
                    color: muted,
                  ),
                ),
              ),
              TextButton(
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  minimumSize: const Size(0, 28),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: () {
                  setState(() {
                    if (allShownSelected) {
                      for (final s in shownSets) {
                        _selectedSetIds.remove(s.id);
                      }
                    } else {
                      for (final s in shownSets) {
                        _selectedSetIds.add(s.id);
                      }
                    }
                  });
                },
                child: Text(
                  _languageFilter == null
                      ? (allShownSelected ? 'Clear All' : 'Select All')
                      : (allShownSelected ? 'Clear Shown' : 'Select Shown'),
                  style: TextStyle(
                    fontSize: 12.5,
                    color: blue,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.separated(
              itemCount: shownSets.length,
              separatorBuilder: (_, __) => const SizedBox(height: 7),
              itemBuilder: (context, index) {
                final setItem = shownSets[index];
                final selected = _selectedSetIds.contains(setItem.id);
                final count = model.getTermCountForSet(setItem.id);
                final langs = model.getLanguagesForSet(setItem.id);

                return InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    setState(() {
                      if (selected) {
                        _selectedSetIds.remove(setItem.id);
                      } else {
                        _selectedSetIds.add(setItem.id);
                      }
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      color: selected
                          ? accent.withValues(alpha: isDark ? 0.16 : 0.08)
                          : surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: selected ? accent : border,
                        width: selected ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          selected
                              ? Icons.check_box_rounded
                              : Icons.check_box_outline_blank_rounded,
                          color: selected
                              ? accent
                              : ThemeColors.hint(context, 0.35),
                          size: 22,
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                setItem.name,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: onSurface,
                                ),
                              ),
                              if (langs.isNotEmpty)
                                Text(
                                  langs.join(' · '),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: muted,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '$count',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: selected ? accent : muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ] else
          Expanded(
            child: Center(
              child: Text(
                'No sets created yet.\nFree Play will shuffle from all ${model.terms.length} saved terms.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, color: muted),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildStepTwo(TermListModel model, List<Term> pool) {
    final isDark = ThemeColors.isDark(context);
    final accent = ThemeColors.accentPurple(context);
    final blue = ThemeColors.accentBlue(context);
    final surface = ThemeColors.surface(context);
    final onSurface = ThemeColors.onSurface(context);
    final muted = ThemeColors.muted(context);
    final border = ThemeColors.border(context, 0.14);

    final poolSize = pool.length;
    final selectedSets =
        model.sets.where((s) => _selectedSetIds.contains(s.id)).toList();
    final langsList = _languagesForPool(pool).toList()..sort();

    final inputBorder = OutlineInputBorder(
      borderSide: BorderSide(
        color: accent.withValues(alpha: 0.65),
        width: 0.9,
      ),
      borderRadius: BorderRadius.circular(10),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _header(
          title: 'Session Settings',
          actionLabel: 'Start',
          actionColor: blue,
          onAction: poolSize == 0 ? null : () => _startSession(pool),
          onBack: () => setState(() => _step = 0),
        ),
        const SizedBox(height: 10),
        _stepBar(),
        const SizedBox(height: 16),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (selectedSets.isNotEmpty) ...[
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
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'SELECTED SETS (${selectedSets.length})',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.6,
                                color: muted,
                              ),
                            ),
                            GestureDetector(
                              onTap: () => setState(() => _step = 0),
                              child: Text(
                                'Edit',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: blue,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 9),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            for (final s in selectedSets.take(6))
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: blue.withValues(
                                    alpha: isDark ? 0.16 : 0.10,
                                  ),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  s.name,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: blue,
                                  ),
                                ),
                              ),
                            if (selectedSets.length > 6)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: ThemeColors.elevated(context),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  '+${selectedSets.length - 6} more',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: muted,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        Divider(height: 22, color: border),
                        if (langsList.isNotEmpty) ...[
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Languages included',
                                style: TextStyle(fontSize: 13.5, color: muted),
                              ),
                              const SizedBox(width: 12),
                              Flexible(
                                child: Text(
                                  langsList.join(', '),
                                  textAlign: TextAlign.right,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: onSurface,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                        ],
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Available pool',
                              style: TextStyle(fontSize: 13.5, color: muted),
                            ),
                            Text(
                              '$poolSize ${poolSize == 1 ? "term" : "terms"}',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: accent,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'How many terms?',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: onSurface,
                                ),
                              ),
                              Text(
                                'Max $poolSize from selected sets',
                                style: TextStyle(fontSize: 12, color: muted),
                              ),
                            ],
                          ),
                          SizedBox(
                            width: 60,
                            height: 36,
                            child: TextField(
                              controller: _countController,
                              keyboardType: TextInputType.number,
                              onChanged: (_) => setState(() {}),
                              onTapOutside: (_) =>
                                  FocusManager.instance.primaryFocus?.unfocus(),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: onSurface,
                              ),
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: ThemeColors.inputFill(context),
                                enabledBorder: inputBorder,
                                focusedBorder: inputBorder,
                                contentPadding: const EdgeInsets.all(4),
                              ),
                            ),
                          ),
                        ],
                      ),
                      Divider(height: 24, color: border),
                      Text(
                        'PROMPT DIRECTION',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                          color: muted,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: isDark
                              ? ThemeColors.darkInput
                              : ThemeColors.black.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(11),
                          border: isDark ? Border.all(color: border) : null,
                        ),
                        child: Row(
                          children: [
                            _buildDirectionSegment(
                              'Term → Def',
                              PromptDirection.termToDef,
                            ),
                            _buildDirectionSegment(
                              'Def → Term',
                              PromptDirection.defToTerm,
                            ),
                            _buildDirectionSegment(
                              'Mixed',
                              PromptDirection.mixed,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TermListModel>(
      builder: (context, model, child) {
        if (!_initializedSelection && model.sets.isNotEmpty) {
          _initializedSelection = true;
          _selectedSetIds.addAll(model.sets.map((s) => s.id));
        } else {
          _selectedSetIds.removeWhere(
            (id) => !model.sets.any((s) => s.id == id),
          );
        }

        final pool = _poolFor(model);

        return Scaffold(
          backgroundColor: ThemeColors.background(context),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
              child: _step == 0
                  ? _buildStepOne(model, pool)
                  : _buildStepTwo(model, pool),
            ),
          ),
        );
      },
    );
  }
}

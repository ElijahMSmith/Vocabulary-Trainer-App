import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:vocab_trainer_app/misc/colors.dart';
import 'package:vocab_trainer_app/models/language_data.dart';
import 'package:vocab_trainer_app/models/term_list.dart';

// ignore: must_be_immutable
class LanguageSelector extends StatefulWidget {
  final String? currentSelection;
  final void Function(String newLanguage) onLanguageSelect;
  OverlayEntry? _overlayRef;

  LanguageSelector(
      {super.key, this.currentSelection, required this.onLanguageSelect});

  void show(BuildContext context) {
    OverlayState overlayState = Overlay.of(context);
    _overlayRef = OverlayEntry(
      builder: (context) {
        return SafeArea(child: this);
      },
    );
    overlayState.insert(_overlayRef!);
  }

  void dismissOverlay() {
    if (_overlayRef != null) {
      _overlayRef!.remove();
      _overlayRef = null;
    }
  }

  @override
  State<LanguageSelector> createState() => _LanguageSelectorState();
}

class _LanguageSelectorState extends State<LanguageSelector>
    with TickerProviderStateMixin {
  late AnimationController _opacityAnimationController;
  late Animation<double> _opacityAnimation;

  final TextEditingController _controller = TextEditingController();
  String filter = "";

  final double TILE_HEIGHT = 44;

  @override
  void initState() {
    _opacityAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );

    _opacityAnimation =
        Tween(begin: 0.0, end: 1.0).animate(_opacityAnimationController);
    _opacityAnimationController.forward();

    _controller.addListener(() {
      setState(() => filter = _controller.text);
    });

    super.initState();
  }

  @override
  void dispose() {
    _opacityAnimationController.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _dismiss() {
    _opacityAnimationController
        .reverse()
        .whenComplete(() => widget._overlayRef?.remove());
  }

  List<Widget> _buildLanguageRows(
    BuildContext context,
    List<String> languages,
    String filter,
  ) {
    final accent = ThemeColors.accentPurple(context);
    final surface = ThemeColors.surface(context);
    final onSurface = ThemeColors.onSurface(context);
    final border = ThemeColors.border(context, 0.14);

    final filtered = languages
        .where((l) => l.toLowerCase().contains(filter.toLowerCase()))
        .toList();

    return [
      for (int i = 0; i < filtered.length; i++) ...[
        Builder(
          builder: (context) {
            final language = filtered[i];
            final isSelected = widget.currentSelection == language;
            return Material(
              color: isSelected ? accent : surface,
              child: InkWell(
                onTap: () {
                  widget.onLanguageSelect(language);
                  widget._overlayRef?.remove();
                },
                child: SizedBox(
                  height: TILE_HEIGHT,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            language,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                              color: isSelected ? Colors.white : onSurface,
                            ),
                          ),
                        ),
                        if (isSelected)
                          const Icon(
                            Icons.check_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
        if (i < filtered.length - 1)
          Divider(height: 1, thickness: 1, color: border),
      ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    const listHeight = 280.0;
    final elevated = ThemeColors.elevated(context);
    final surface = ThemeColors.surface(context);
    final onSurface = ThemeColors.onSurface(context);
    final muted = ThemeColors.muted(context);
    final border = ThemeColors.border(context, 0.14);
    final isDark = ThemeColors.isDark(context);

    return Consumer<TermListModel>(builder: (context, termModel, child) {
      final nMostRecentList = termModel.getNMostRecent(7);

      return Scaffold(
        backgroundColor: Colors.transparent,
        resizeToAvoidBottomInset: true,
        body: FadeTransition(
          opacity: _opacityAnimation,
          child: Stack(
            children: [
              ModalBarrier(
                color: Colors.black.withValues(alpha: isDark ? 0.68 : 0.42),
                dismissible: true,
                onDismiss: _dismiss,
              ),
              Center(
                child: SingleChildScrollView(
                  padding:
                      const EdgeInsets.symmetric(vertical: 20, horizontal: 22),
                  child: Container(
                    width: double.infinity,
                    constraints: const BoxConstraints(maxWidth: 380),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      color: elevated,
                      border: Border.all(color: border),
                      boxShadow: [
                        BoxShadow(
                          blurRadius: 28,
                          offset: const Offset(0, 10),
                          color: Colors.black
                              .withValues(alpha: isDark ? 0.55 : 0.20),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          "Select Language",
                          style: TextStyle(
                            color: onSurface,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _controller,
                          style: TextStyle(fontSize: 14.5, color: onSurface),
                          decoration: InputDecoration(
                            isDense: true,
                            filled: true,
                            fillColor: ThemeColors.inputFill(context),
                            hintText: "Search languages…",
                            hintStyle: TextStyle(
                              fontSize: 14.5,
                              color: ThemeColors.hint(context),
                            ),
                            prefixIcon: Icon(
                              Icons.search_rounded,
                              size: 20,
                              color: ThemeColors.hint(context),
                            ),
                            contentPadding:
                                const EdgeInsets.symmetric(vertical: 10),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(11),
                              borderSide: BorderSide(color: border),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(11),
                              borderSide: BorderSide(
                                color: ThemeColors.accentPurple(context),
                                width: 1.3,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          height: listHeight,
                          decoration: BoxDecoration(
                            color: surface,
                            border: Border.all(color: border),
                            borderRadius: BorderRadius.circular(13),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: ListView(
                            children: [
                              if (_controller.text.isEmpty &&
                                  nMostRecentList.isNotEmpty) ...[
                                Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(14, 8, 14, 4),
                                  child: Text(
                                    "MOST RECENTLY USED",
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.6,
                                      color: muted,
                                    ),
                                  ),
                                ),
                                ..._buildLanguageRows(
                                  context,
                                  nMostRecentList,
                                  filter,
                                ),
                                Divider(
                                    height: 1, thickness: 1, color: border),
                              ],
                              Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(14, 8, 14, 4),
                                child: Text(
                                  "ALL LANGUAGES",
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.6,
                                    color: muted,
                                  ),
                                ),
                              ),
                              ..._buildLanguageRows(
                                context,
                                allLanguages,
                                filter,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton(
                          onPressed: _dismiss,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: onSurface,
                            backgroundColor: surface,
                            side: BorderSide(color: border),
                            padding: const EdgeInsets.symmetric(vertical: 11),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                          child: const Text(
                            "Cancel",
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}

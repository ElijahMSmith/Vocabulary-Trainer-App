import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:vocab_trainer_app/misc/colors.dart';
import 'package:vocab_trainer_app/misc/db_helper.dart';
import 'package:vocab_trainer_app/misc/notification_service.dart';
import 'package:vocab_trainer_app/misc/shared_preferences_helper.dart';
import 'package:vocab_trainer_app/models/term.dart';
import 'package:vocab_trainer_app/models/term_list.dart';
import 'package:vocab_trainer_app/pages/enter.dart';
import 'package:vocab_trainer_app/pages/practice.dart';
import 'package:vocab_trainer_app/pages/search.dart';
import 'package:vocab_trainer_app/pages/settings.dart';
import 'package:vocab_trainer_app/widgets/miscellaneous/splash.dart';

void main() {
  runApp(const App());
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    SystemChrome.setPreferredOrientations(
        [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
    return ChangeNotifierProvider(
      create: (context) => TermListModel(),
      child: Consumer<TermListModel>(
        builder: (context, model, child) {
          return MaterialApp(
            title: 'Vocab Trainer',
            theme: buildLightTheme(),
            darkTheme: buildDarkTheme(),
            themeMode: model.useDarkTheme ? ThemeMode.dark : ThemeMode.light,
            home: const Framework(),
          );
        },
      ),
    );
  }
}

class Framework extends StatefulWidget {
  const Framework({super.key});

  @override
  State<Framework> createState() => _FrameworkState();
}

enum AppState { READY, LOADING, FAILED }

class _FrameworkState extends State<Framework> {
  final DBHelper db = DBHelper();
  final SPHelper sp = SPHelper();
  final GlobalKey<NavigatorState> _settingsNavKey = GlobalKey<NavigatorState>();

  AppState loadingState = AppState.LOADING;

  late PageController _pageController;
  int _pageIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _pageIndex, keepPage: true);
    loadResources();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void loadResources() async {
    const LOADING_TIMEOUT_MS = 10000;

    Timer timerOuter =
        Timer(const Duration(milliseconds: LOADING_TIMEOUT_MS), () {
      setState(() {
        loadingState = AppState.FAILED;
      });
    });

    await sp.initialize();
    debugPrint("Loaded SP");

    await db.initialize();
    debugPrint("Loaded DB");

    await NotificationService().initialize();
    debugPrint("Loaded Notifications");

    Term.nextId = await db.getNextId();
    if (!mounted) return;
    final model = Provider.of<TermListModel>(context, listen: false);
    model.setDarkTheme(sp.useDarkTheme);
    await model.loadTerms();

    timerOuter.cancel();

    setState(() {
      loadingState = AppState.READY;
    });
  }

  void _handleTap(int index) {
    if (index == 3 && _pageIndex == 3) {
      // Tapping Settings again pops any open sub-page back to root Settings.
      _settingsNavKey.currentState?.popUntil((route) => route.isFirst);
      return;
    }
    setState(() {
      _pageIndex = index;
      _pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOut,
      );
    });
  }

  Widget _buildNavItem({
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required int index,
  }) {
    final isActive = _pageIndex == index;
    final color = isActive
        ? ThemeColors.accentPurple(context)
        : ThemeColors.muted(context);

    return Expanded(
      child: InkWell(
        onTap: () => _handleTap(index),
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(isActive ? activeIcon : icon, size: 22, color: color),
              const SizedBox(height: 3),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                  color: color,
                  height: 1.0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loadingState != AppState.READY) return SplashScreen(loadingState);

    return Scaffold(
      backgroundColor: ThemeColors.background(context),
      body: SizedBox.expand(
        child: PageView(
          controller: _pageController,
          onPageChanged: (index) {
            setState(() => _pageIndex = index);
          },
          children: [
            const Practice(),
            const Enter(),
            const Search(),
            Navigator(
              key: _settingsNavKey,
              onGenerateRoute: (routeSettings) => MaterialPageRoute<void>(
                builder: (_) => const Settings(),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: ThemeColors.surface(context),
          border: Border(
            top: BorderSide(
              color: ThemeColors.border(context, 0.14),
              width: 1,
            ),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              _buildNavItem(
                icon: Icons.adjust_rounded,
                activeIcon: Icons.adjust_rounded,
                label: 'Practice',
                index: 0,
              ),
              _buildNavItem(
                icon: Icons.add_circle_outline_rounded,
                activeIcon: Icons.add_circle_rounded,
                label: 'Enter',
                index: 1,
              ),
              _buildNavItem(
                icon: Icons.search_rounded,
                activeIcon: Icons.search_rounded,
                label: 'Search',
                index: 2,
              ),
              _buildNavItem(
                icon: Icons.settings_outlined,
                activeIcon: Icons.settings_rounded,
                label: 'Settings',
                index: 3,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

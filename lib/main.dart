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
  DBHelper db = DBHelper();
  SPHelper sp = SPHelper();

  AppState loadingState = AppState.LOADING;

  late PageController _pageController;
  int _pageIndex = 1;

  @override
  void initState() {
    super.initState();

    _pageController = PageController(initialPage: _pageIndex, keepPage: true);
    loadResources();
  }

  @override
  void dispose() {
    super.dispose();
    _pageController.dispose();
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
    setState(() {
      _pageIndex = index;
      _pageController.animateToPage(index,
          duration: const Duration(milliseconds: 350), curve: Curves.easeOut);
    });
  }

  BottomNavigationBarItem createNavigationBarItem(
      IconData type, String label, int index) {
    const SIZE_ACTIVE = 35.0;
    const SIZE_INACTIVE = 30.0;

    return BottomNavigationBarItem(
      icon: Container(
        padding: const EdgeInsets.symmetric(vertical: 0),
        child: Icon(
          type,
          size: _pageIndex == index ? SIZE_ACTIVE : SIZE_INACTIVE,
        ),
      ),
      label: label,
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
          children: const [
            Enter(),
            Practice(),
            Search(),
            Settings(),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          borderRadius: const BorderRadius.only(
            topRight: Radius.circular(20),
            topLeft: Radius.circular(20),
          ),
          boxShadow: [
            BoxShadow(
              blurRadius: 5,
              color: Colors.black.withValues(alpha: .25),
            )
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            topRight: Radius.circular(20),
            topLeft: Radius.circular(20),
          ),
          child: BottomNavigationBar(
            backgroundColor: ThemeColors.surface(context),
            items: <BottomNavigationBarItem>[
              createNavigationBarItem(Icons.add_circle_rounded, "Enter", 0),
              createNavigationBarItem(
                  Icons.fitness_center_rounded, "Practice", 1),
              createNavigationBarItem(Icons.search_rounded, "Search", 2),
              createNavigationBarItem(Icons.settings_rounded, "Settings", 3),
            ],
            type: BottomNavigationBarType.fixed,
            onTap: _handleTap,
            currentIndex: _pageIndex,
            showSelectedLabels: false,
            showUnselectedLabels: false,
            selectedItemColor: ThemeColors.accentPurple(context),
            unselectedItemColor:
                ThemeColors.onSurface(context).withValues(alpha: .3),
          ),
        ),
      ),
    );
  }
}

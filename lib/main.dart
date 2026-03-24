import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'Constance/theme.dart';
import 'Splash/onboarding.dart';
import 'Splash/spash_screen.dart';
import 'Widget/pageview.dart';
import 'auth/auth_gate.dart';
import 'firebase_options.dart';
import 'package:hive_flutter/hive_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await FirebaseAppCheck.instance.activate(
    //androidProvider: AndroidProvider.playIntegrity,    // or .safetyNet / .debug/ for web
    androidProvider: AndroidProvider.debug,
  );

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]).then(
        (_) => runApp(const MyApp()),
  );

}

class MyApp extends StatefulWidget {
  // Keeping this for backwards compatibility if other files still call it
  static setCustomeTheme(BuildContext context, int index) {
    final _MyAppState? state = context.findAncestorStateOfType<_MyAppState>();
    state!.setCustomeTheme(index);
  }

  const MyApp({Key? key}) : super(key: key);

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    _loadThemeFromFirestore();
  }

  Future<void> _loadThemeFromFirestore() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      DocumentSnapshot userDoc = await FirebaseFirestore.instance
          .collection('Users')
          .doc(user.uid)
          .get();
      if (userDoc.exists) {
        bool isDarkMode = userDoc.get('darkMode') ?? false;
        // 1. Update the notifier instead of calling setState()
        AppTheme.isLightThemeNotifier.value = !isDarkMode;
      }
    }
  }

  setCustomeTheme(int index) {
    // 2. Update the notifier here too
    if (index == 6) {
      AppTheme.isLightThemeNotifier.value = true;
    } else if (index == 7) {
      AppTheme.isLightThemeNotifier.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    // 3. Wrap everything in the ValueListenableBuilder
    return ValueListenableBuilder<bool>(
      valueListenable: AppTheme.isLightThemeNotifier,
      builder: (context, isLightTheme, child) {

        // 4. Update the system UI safely whenever the theme changes
        SystemChrome.setSystemUIOverlayStyle(
          SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness:
            isLightTheme ? Brightness.dark : Brightness.light,
            statusBarBrightness:
            isLightTheme ? Brightness.light : Brightness.dark,
            systemNavigationBarColor: Colors.black,
            systemNavigationBarDividerColor: Colors.grey,
            systemNavigationBarIconBrightness:
            isLightTheme ? Brightness.dark : Brightness.light,
          ),
        );

        return MaterialApp(
          scrollBehavior: const ScrollBehavior(),
          title: "CareGiver",
          // This will rebuild with the new theme instantly
          theme: AppTheme.getTheme(),
          debugShowCheckedModeBanner: false,
          home: const AuthGate(),
          //routes: routes,
        );
      },
    );
  }

  var routes = <String, WidgetBuilder>{
    Routes.AUTH: (BuildContext context) => const AuthGate(),
    Routes.SPLASH: (BuildContext context) => SplashScreen(),
    Routes.INTRODUCTION: (BuildContext context) => const OnBoardingScreen(),
    Routes.HOME: (BuildContext context) => const AuthGate(),
  };
}

class Routes {
  static String SPLASH = "/";
  static const String INTRODUCTION = "/Splash/onboarding";
  static const String HOME = "/home/HomeScreen1";
  static const String AUTH = "/auth/Auth";
}
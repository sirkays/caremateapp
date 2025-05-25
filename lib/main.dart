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
        setState(() {
          AppTheme.isLightTheme = !isDarkMode;
        });
      }
    }
  }
  setCustomeTheme(int index) {
    if (index == 6) {
      setState(() {
        AppTheme.isLightTheme = true;
      });
    } else if (index == 7) {
      setState(() {
        AppTheme.isLightTheme = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    Future.delayed(const Duration(milliseconds: 1)).then(
          (value) => SystemChrome.setSystemUIOverlayStyle(
        SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness:
          AppTheme.isLightTheme ? Brightness.dark : Brightness.light,
          statusBarBrightness:
          AppTheme.isLightTheme ? Brightness.light : Brightness.dark,
          systemNavigationBarColor: Colors.black,
          systemNavigationBarDividerColor: Colors.grey,
          systemNavigationBarIconBrightness:
          AppTheme.isLightTheme ? Brightness.dark : Brightness.light,
        ),
      ),
    );
    return MaterialApp(
      scrollBehavior: const ScrollBehavior(),
      title: "CareGiver",
      theme: AppTheme.getTheme(),
      debugShowCheckedModeBanner: false,
      home: const AuthGate(),
      //routes: routes,
      //initialRoute: Routes.AUTH, // Set initial route based on login status
    );
  }


  var routes = <String, WidgetBuilder>{
    Routes.AUTH: (BuildContext context) => AuthGate(),
    Routes.SPLASH: (BuildContext context) => SplashScreen(),
    Routes.INTRODUCTION: (BuildContext context) => OnBoardingScreen(),
    Routes.HOME: (BuildContext context) => AuthGate(),
  };
}

class Routes {
  static String SPLASH = "/";
  static const String INTRODUCTION = "/Splash/onboarding";
  static const String HOME = "/home/HomeScreen1";
  static const String AUTH = "/auth/Auth";
}
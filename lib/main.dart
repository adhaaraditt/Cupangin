import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/splash_screen.dart';
import 'theme/cupangin_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );
  runApp(const CupanginApp());
}

class CupanginApp extends StatelessWidget {
  final Widget? home;

  const CupanginApp({super.key, this.home});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cupangin',
      debugShowCheckedModeBanner: false,
      theme: CupanginTheme.light,
      home: home ?? const SplashScreen(),
    );
  }
}
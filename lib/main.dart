import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'data/i18n.dart';
import 'data/profile.dart';
import 'screens/home.dart';
import 'ui.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: navBg,
  ));
  final profile = await readProfile();
  appLanguage.value = profile.language;
  runApp(const JanNiveshApp());
}

class JanNiveshApp extends StatelessWidget {
  const JanNiveshApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Jan Nivesh',
        debugShowCheckedModeBanner: false,
        theme: ThemeData.dark(useMaterial3: true).copyWith(scaffoldBackgroundColor: bg),
        home: const HomeScreen(),
      );
}

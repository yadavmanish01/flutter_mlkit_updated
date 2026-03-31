import 'package:flutter/material.dart';
import 'package:flutter_mlkit/home/home.dart';
import 'package:flutter_mlkit/theme/app_theme.dart';

void main(){runApp(MyApp());}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      debugShowCheckedModeBanner: false,
      home:HomeView(),
    );
  }
}

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'UI/attendance_page.dart';
import 'UI/dashboard_page.dart';
import 'UI/student_list.dart';
void main() {


   WidgetsFlutterBinding.ensureInitialized();

  // Only for desktop (Windows/Linux/macOS)
  if (!kIsWeb && (defaultTargetPlatform == TargetPlatform.windows ||
      defaultTargetPlatform == TargetPlatform.linux ||
      defaultTargetPlatform == TargetPlatform.macOS)) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Institution Management',
      theme: ThemeData.dark(),
      home: const DashboardPage(),
    );
  }
}


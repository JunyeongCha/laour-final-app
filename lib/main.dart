// lib/main.dart
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/date_symbol_data_local.dart'; // [핵심 수정 1] '달력 준비' 도구 임포트
import 'package:laour_final_app/models/app_settings.dart';
import 'package:laour_final_app/models/cycle.dart';
import 'package:laour_final_app/screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // [핵심 수정 2] Hive를 초기화하기 전에, '한국어 달력'을 먼저 준비시킵니다.
  await initializeDateFormatting(); 

  await Hive.initFlutter();

  Hive.registerAdapter(CycleAdapter());
  Hive.registerAdapter(TradeRecordAdapter());
  Hive.registerAdapter(AppSettingsAdapter());

  await Hive.openBox<Cycle>('cycles');
  await Hive.openBox<TradeRecord>('trade_records');
  await Hive.openBox<AppSettings>('settings');

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Laour Final App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
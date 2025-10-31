// lib/main.dart
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:laour_final_app/models/app_settings.dart';
import 'package:laour_final_app/models/cycle.dart';
import 'package:laour_final_app/screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  Hive.registerAdapter(CycleAdapter());
  Hive.registerAdapter(TradeRecordAdapter());
  Hive.registerAdapter(AppSettingsAdapter());

  // [추가] 앞으로 사용할 데이터 창고들을 미리 엽니다.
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
      // [수정] 앱의 첫 화면을 HomeScreen으로 변경합니다.
      home: const HomeScreen(),
    );
  }
}
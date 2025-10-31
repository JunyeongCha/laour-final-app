// lib/main.dart
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:laour_final_app/models/app_settings.dart';
import 'package:laour_final_app/models/cycle.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  // [추가] Hive에게 우리가 만든 설계도와 번역기를 알려줍니다.
  Hive.registerAdapter(CycleAdapter());
  Hive.registerAdapter(TradeRecordAdapter());
  Hive.registerAdapter(AppSettingsAdapter());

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
      home: const Scaffold(
        body: Center(
          // [수정] 화면 메시지를 변경하여 2단계 성공을 확인합니다.
          child: Text('2단계 성공: 데이터 설계 완료!'),
        ),
      ),
    );
  }
}
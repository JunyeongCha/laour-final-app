// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:laour_final_app/models/cycle.dart';
import 'package:laour_final_app/screens/add_cycle_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('나의 사이클 목록')),
      // [핵심 수정] ValueListenableBuilder는 'cycles' 창고의 변화를 실시간으로 감지하고
      // builder 내부에서 'box' 객체를 안전하게 전달해줍니다.
      body: ValueListenableBuilder<Box<Cycle>>(
        valueListenable: Hive.box<Cycle>('cycles').listenable(),
        builder: (context, box, _) {
          final cycles = box.values.toList().cast<Cycle>();

          if (cycles.isEmpty) {
            return const Center(
              child: Text('아직 생성된 사이클이 없습니다.\n아래 + 버튼을 눌러 시작하세요!'),
            );
          }

          return ListView.builder(
            itemCount: cycles.length,
            itemBuilder: (context, index) {
              final cycle = cycles[index];
              return Card(
                margin: const EdgeInsets.all(8.0),
                child: ListTile(
                  title: Text(cycle.name),
                  subtitle: Text('종목: ${cycle.ticker}'),
                  onTap: () {
                    // TODO: 4단계에서 상세 페이지로 이동하는 기능 구현
                  },
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (context) => const AddCycleScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
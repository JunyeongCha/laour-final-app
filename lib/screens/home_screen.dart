// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:laour_final_app/models/cycle.dart';
import 'package:laour_final_app/screens/add_cycle_screen.dart';
import 'package:laour_final_app/screens/cycle_detail_screen.dart'; // [추가]

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('나의 사이클 목록')),
      body: ValueListenableBuilder<Box<Cycle>>(
        valueListenable: Hive.box<Cycle>('cycles').listenable(),
        builder: (context, box, _) {
          final cycles = box.values.toList().cast<Cycle>();

          if (cycles.isEmpty) {
            return const Center(child: Text('아직 생성된 사이클이 없습니다.'));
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
                  trailing: const Icon(Icons.arrow_forward_ios), // [추가]
                  onTap: () {
                    // [핵심 수정] 탭하면 CycleDetailScreen으로 이동합니다.
                    // 생성자에 'cycle' 객체를 전달하여 어떤 사이클인지 알려줍니다.
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => CycleDetailScreen(cycle: cycle),
                      ),
                    );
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
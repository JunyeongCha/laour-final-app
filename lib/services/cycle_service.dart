// lib/services/cycle_service.dart
import 'package:flutter/foundation.dart'; // [핵심 수정] ValueListenable을 사용하기 위해 이 줄을 추가합니다.
import 'package:hive_flutter/hive_flutter.dart';
import 'package:laour_final_app/models/cycle.dart';

class CycleService {
  final Box<Cycle> _cycleBox = Hive.box<Cycle>('cycles');

  List<Cycle> getAllCycles() {
    return _cycleBox.values.toList();
  }

  // [수정] 더 정확한 타입 <Box<Cycle>>을 명시해줍니다.
  ValueListenable<Box<Cycle>> listenToCycles() {
    return _cycleBox.listenable();
  }

  Future<void> addCycle(Cycle cycle) async {
    await _cycleBox.add(cycle);
  }

  Future<void> updateCycle(Cycle cycle) async {
    await cycle.save();
  }

  Future<void> deleteCycle(Cycle cycle) async {
    await cycle.delete();
  }
}
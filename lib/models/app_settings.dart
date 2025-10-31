// lib/models/app_settings.dart
import 'package:hive/hive.dart';

part 'app_settings.g.dart';

@HiveType(typeId: 3)
class AppSettings extends HiveObject {
  @HiveField(0)
  double targetGoal;

  @HiveField(1)
  double totalEarnings;

  AppSettings({
    this.targetGoal = 0.0,
    this.totalEarnings = 0.0,
  });
}
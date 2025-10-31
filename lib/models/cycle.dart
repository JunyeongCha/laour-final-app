// lib/models/cycle.dart
import 'package:hive/hive.dart';

part 'cycle.g.dart'; // Hive가 자동으로 생성할 파일

// Hive가 이 클래스를 인식하도록 하는 '스티커'입니다.
// typeId는 앱 전체에서 겹치지 않는 고유한 번호여야 합니다.
@HiveType(typeId: 1)
class Cycle extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String name;

  @HiveField(2)
  late String ticker;

  @HiveField(3)
  late double totalInvestmentAmount;

  @HiveField(4)
  late int divisionCount;

  @HiveField(5)
  late double targetProfitPercentage;
  
  @HiveField(6)
  late String status; // 'inProgress', 'completed' 등의 상태를 문자열로 저장

  @HiveField(7)
  late DateTime createdAt;

  @HiveField(8)
  DateTime? completedAt;

  // Hive는 관계형 데이터베이스가 아니므로, 거래 기록 목록을 직접 가집니다.
  @HiveField(9)
  late HiveList<TradeRecord> tradeRecords;

  // 1회 매수금을 계산하는 편의용 getter
  double get amountPerDivision => totalInvestmentAmount / divisionCount;
}

// Hive는 Enum을 직접 저장하지 못하므로, 거래 기록 클래스도 여기에 함께 정의합니다.
@HiveType(typeId: 2)
class TradeRecord extends HiveObject {
  @HiveField(0)
  late String id;
  
  @HiveField(1)
  late String type; // 'locBuy', 'manualBuy' 등의 타입을 문자열로 저장

  @HiveField(2)
  late double price;

  @HiveField(3)
  late double quantity;

  @HiveField(4)
  late DateTime timestamp;

  @HiveField(5)
  late bool isPlanned;

  double get totalAmount => price * quantity;
}
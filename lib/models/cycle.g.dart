// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cycle.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class CycleAdapter extends TypeAdapter<Cycle> {
  @override
  final int typeId = 1;

  @override
  Cycle read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Cycle()
      ..id = fields[0] as String
      ..name = fields[1] as String
      ..ticker = fields[2] as String
      ..totalInvestmentAmount = fields[3] as double
      ..divisionCount = fields[4] as int
      ..targetProfitPercentage = fields[5] as double
      ..status = fields[6] as String
      ..createdAt = fields[7] as DateTime
      ..completedAt = fields[8] as DateTime?
      ..tradeRecords = (fields[9] as HiveList).castHiveList();
  }

  @override
  void write(BinaryWriter writer, Cycle obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.ticker)
      ..writeByte(3)
      ..write(obj.totalInvestmentAmount)
      ..writeByte(4)
      ..write(obj.divisionCount)
      ..writeByte(5)
      ..write(obj.targetProfitPercentage)
      ..writeByte(6)
      ..write(obj.status)
      ..writeByte(7)
      ..write(obj.createdAt)
      ..writeByte(8)
      ..write(obj.completedAt)
      ..writeByte(9)
      ..write(obj.tradeRecords);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CycleAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class TradeRecordAdapter extends TypeAdapter<TradeRecord> {
  @override
  final int typeId = 2;

  @override
  TradeRecord read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TradeRecord()
      ..id = fields[0] as String
      ..type = fields[1] as String
      ..price = fields[2] as double
      ..quantity = fields[3] as double
      ..timestamp = fields[4] as DateTime
      ..isPlanned = fields[5] as bool;
  }

  @override
  void write(BinaryWriter writer, TradeRecord obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.type)
      ..writeByte(2)
      ..write(obj.price)
      ..writeByte(3)
      ..write(obj.quantity)
      ..writeByte(4)
      ..write(obj.timestamp)
      ..writeByte(5)
      ..write(obj.isPlanned);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TradeRecordAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

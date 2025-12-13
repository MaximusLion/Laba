// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'calculation_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class CalculationDataAdapter extends TypeAdapter<CalculationData> {
  @override
  final int typeId = 1;

  @override
  CalculationData read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CalculationData(
      temperature: fields[0] as double,
      humidity: fields[1] as double,
      heatIndex: fields[2] as double,
      resultDescription: fields[3] as String,
      timestamp: fields[4] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, CalculationData obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.temperature)
      ..writeByte(1)
      ..write(obj.humidity)
      ..writeByte(2)
      ..write(obj.heatIndex)
      ..writeByte(3)
      ..write(obj.resultDescription)
      ..writeByte(4)
      ..write(obj.timestamp);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CalculationDataAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

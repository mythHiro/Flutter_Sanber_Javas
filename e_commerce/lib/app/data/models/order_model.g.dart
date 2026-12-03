// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class OrderModelAdapter extends TypeAdapter<OrderModel> {
  @override
  final typeId = 3;

  @override
  OrderModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return OrderModel(
      id: fields[0] as String,
      createdAt: fields[1] as DateTime,
      items: (fields[2] as List).cast<OrderItemModel>(),
      recipientName: fields[3] as String,
      phone: fields[4] as String,
      address: fields[5] as String,
      courier: fields[6] as String,
      shippingCost: (fields[7] as num).toInt(),
      paymentMethod: fields[8] as String,
      subtotal: (fields[9] as num).toInt(),
      tax: (fields[10] as num).toInt(),
      discount: (fields[11] as num).toInt(),
      couponCode: fields[12] as String,
      totalAmount: (fields[13] as num).toInt(),
      status: fields[14] == null ? 'Diproses' : fields[14] as String,
    );
  }

  @override
  void write(BinaryWriter writer, OrderModel obj) {
    writer
      ..writeByte(15)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.createdAt)
      ..writeByte(2)
      ..write(obj.items)
      ..writeByte(3)
      ..write(obj.recipientName)
      ..writeByte(4)
      ..write(obj.phone)
      ..writeByte(5)
      ..write(obj.address)
      ..writeByte(6)
      ..write(obj.courier)
      ..writeByte(7)
      ..write(obj.shippingCost)
      ..writeByte(8)
      ..write(obj.paymentMethod)
      ..writeByte(9)
      ..write(obj.subtotal)
      ..writeByte(10)
      ..write(obj.tax)
      ..writeByte(11)
      ..write(obj.discount)
      ..writeByte(12)
      ..write(obj.couponCode)
      ..writeByte(13)
      ..write(obj.totalAmount)
      ..writeByte(14)
      ..write(obj.status);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OrderModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

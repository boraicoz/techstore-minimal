// GENERATED CODE - DO NOT MODIFY BY HAND
// This is a manual adapter since build_runner isn't run at project creation time.
// Run: flutter pub run build_runner build --delete-conflicting-outputs

part of 'product_model.dart';

class ProductAdapter extends TypeAdapter<Product> {
  @override
  final int typeId = 0;

  @override
  Product read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Product(
      id: fields[0] as int,
      title: fields[1] as String,
      description: fields[2] as String,
      price: fields[3] as double,
      rating: fields[4] as double,
      thumbnail: fields[5] as String,
      images: (fields[6] as List).cast<String>(),
      category: fields[7] as String,
      brand: fields[8] as String,
      stock: fields[9] as int,
      discountPercentage: fields[10] as double,
      sku: fields[11] as String?,
      weight: fields[12] as double?,
      tags: (fields[13] as List).cast<String>(),
    );
  }

  @override
  void write(BinaryWriter writer, Product obj) {
    writer
      ..writeByte(14)
      ..writeByte(0)..write(obj.id)
      ..writeByte(1)..write(obj.title)
      ..writeByte(2)..write(obj.description)
      ..writeByte(3)..write(obj.price)
      ..writeByte(4)..write(obj.rating)
      ..writeByte(5)..write(obj.thumbnail)
      ..writeByte(6)..write(obj.images)
      ..writeByte(7)..write(obj.category)
      ..writeByte(8)..write(obj.brand)
      ..writeByte(9)..write(obj.stock)
      ..writeByte(10)..write(obj.discountPercentage)
      ..writeByte(11)..write(obj.sku)
      ..writeByte(12)..write(obj.weight)
      ..writeByte(13)..write(obj.tags);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProductAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class CartItemAdapter extends TypeAdapter<CartItem> {
  @override
  final int typeId = 1;

  @override
  CartItem read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CartItem(
      product: fields[0] as Product,
      quantity: fields[1] as int,
    );
  }

  @override
  void write(BinaryWriter writer, CartItem obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)..write(obj.product)
      ..writeByte(1)..write(obj.quantity);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CartItemAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

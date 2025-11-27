import 'package:hive/hive.dart';

@HiveType(typeId: 1)
class Resto extends HiveObject {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String name;
  @HiveField(2)
  final String image;
  @HiveField(3)
  final String address;
  @HiveField(4)
  final double rating;
  @HiveField(5)
  final String category;
  @HiveField(6)
  final String description;

  Resto({
    required this.id,
    required this.name,
    required this.image,
    required this.address,
    required this.rating,
    required this.category,
    required this.description,
  });

  factory Resto.fromJson(Map<String, dynamic> json) {
    // FUNGSI BANTUAN: Menangani data yang bisa berupa List atau String
    String parseToString(dynamic value) {
      if (value == null) return "-";
      if (value is List) {
        // Jika data berupa List ["Action", "Horror"], gabung jadi "Action, Horror"
        return value.join(", "); 
      }
      return value.toString();
    }

    return Resto(
      id: json['id'].toString(), // Paksa jadi string
      name: json['title'] ?? 'No Title',
      image: json['pictureId'] ?? 'https://via.placeholder.com/150',
      address: json['address'] ?? 'No Address',
      
      // Rating: Tangani int, double, atau string angka
      rating: double.tryParse(json['rating'].toString()) ?? 0.0,
      
      // INI PERBAIKAN UTAMANYA:
      // API mungkin mengirim genre atau cast sebagai List, kita ubah jadi String aman
      category: parseToString(json['categories']), 
      
      description: parseToString(json['description']),
    );
  }
}

// Adapter Hive Tetap Sama
class RestoAdapter extends TypeAdapter<Resto> {
  @override
  final int typeId = 1;

  @override
  Resto read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Resto(
      id: fields[0] as String,
      name: fields[1] as String,
      image: fields[2] as String,
      address: fields[3] as String,
      rating: fields[4] as double,
      category: fields[5] as String,
      description: fields[6] as String,
    );
  }

  @override
  void write(BinaryWriter writer, Resto obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.image)
      ..writeByte(3)
      ..write(obj.address)
      ..writeByte(4)
      ..write(obj.rating)
      ..writeByte(5)
      ..write(obj.category)
      ..writeByte(6)
      ..write(obj.description);
  }
}
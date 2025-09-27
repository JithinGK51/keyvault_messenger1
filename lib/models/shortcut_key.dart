import 'package:hive/hive.dart';
import 'package:json_annotation/json_annotation.dart';

part 'shortcut_key.g.dart';

@HiveType(typeId: 0)
@JsonSerializable()
class ShortcutKey {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String description;

  @HiveField(3)
  final String? imagePath;

  @HiveField(4)
  final String? filePath;

  @HiveField(5)
  final String? fileName;

  @HiveField(6)
  final String? fileType;

  @HiveField(7)
  final DateTime createdAt;

  @HiveField(8)
  final DateTime updatedAt;

  @HiveField(9)
  final List<String> tags;

  @HiveField(10)
  final bool isFavorite;

  ShortcutKey({
    required this.id,
    required this.name,
    required this.description,
    this.imagePath,
    this.filePath,
    this.fileName,
    this.fileType,
    required this.createdAt,
    required this.updatedAt,
    this.tags = const [],
    this.isFavorite = false,
  });

  factory ShortcutKey.fromJson(Map<String, dynamic> json) =>
      _$ShortcutKeyFromJson(json);

  Map<String, dynamic> toJson() => _$ShortcutKeyToJson(this);

  ShortcutKey copyWith({
    String? id,
    String? name,
    String? description,
    String? imagePath,
    String? filePath,
    String? fileName,
    String? fileType,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<String>? tags,
    bool? isFavorite,
  }) {
    return ShortcutKey(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      imagePath: imagePath ?? this.imagePath,
      filePath: filePath ?? this.filePath,
      fileName: fileName ?? this.fileName,
      fileType: fileType ?? this.fileType,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      tags: tags ?? this.tags,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  @override
  String toString() {
    return 'ShortcutKey(id: $id, name: $name, description: $description)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ShortcutKey && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

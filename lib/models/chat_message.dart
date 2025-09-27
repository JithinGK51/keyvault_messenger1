import 'package:hive/hive.dart';
import 'package:json_annotation/json_annotation.dart';
import 'shortcut_key.dart';

part 'chat_message.g.dart';

@HiveType(typeId: 3)
@JsonSerializable()
class ChatMessage {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String content;

  @HiveField(2)
  final DateTime timestamp;

  @HiveField(3)
  final MessageType type;

  @HiveField(4)
  final ShortcutKey? shortcutKey;

  @HiveField(5)
  final bool isFromUser;

  @HiveField(6)
  final String? imagePath;

  @HiveField(7)
  final String? filePath;

  @HiveField(8)
  final String? fileName;

  @HiveField(9)
  final String? fileType;

  ChatMessage({
    required this.id,
    required this.content,
    required this.timestamp,
    required this.type,
    this.shortcutKey,
    required this.isFromUser,
    this.imagePath,
    this.filePath,
    this.fileName,
    this.fileType,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) =>
      _$ChatMessageFromJson(json);

  Map<String, dynamic> toJson() => _$ChatMessageToJson(this);

  ChatMessage copyWith({
    String? id,
    String? content,
    DateTime? timestamp,
    MessageType? type,
    ShortcutKey? shortcutKey,
    bool? isFromUser,
    String? imagePath,
    String? filePath,
    String? fileName,
    String? fileType,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      content: content ?? this.content,
      timestamp: timestamp ?? this.timestamp,
      type: type ?? this.type,
      shortcutKey: shortcutKey ?? this.shortcutKey,
      isFromUser: isFromUser ?? this.isFromUser,
      imagePath: imagePath ?? this.imagePath,
      filePath: filePath ?? this.filePath,
      fileName: fileName ?? this.fileName,
      fileType: fileType ?? this.fileType,
    );
  }

  @override
  String toString() {
    return 'ChatMessage(id: $id, content: $content, type: $type)';
  }
}

@HiveType(typeId: 4)
enum MessageType {
  @HiveField(0)
  text,
  @HiveField(1)
  shortcut,
  @HiveField(2)
  image,
  @HiveField(3)
  file,
  @HiveField(4)
  system,
}

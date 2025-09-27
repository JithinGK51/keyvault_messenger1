import 'package:hive_flutter/hive_flutter.dart';
import '../models/shortcut_key.dart';
import '../models/app_settings.dart';
import '../models/chat_message.dart';
import '../models/adapters.dart';

class StorageService {
  static const String _shortcutKeysBox = 'shortcut_keys';
  static const String _appSettingsBox = 'app_settings';
  static const String _chatMessagesBox = 'chat_messages';

  static late Box<ShortcutKey> _shortcutKeysBoxInstance;
  static late Box<AppSettings> _appSettingsBoxInstance;
  static late Box<ChatMessage> _chatMessagesBoxInstance;

  static Future<void> init() async {
    await Hive.initFlutter();

    // Register adapters
    HiveAdapters.registerAdapters();

    // Open boxes
    _shortcutKeysBoxInstance = await Hive.openBox<ShortcutKey>(
      _shortcutKeysBox,
    );
    _appSettingsBoxInstance = await Hive.openBox<AppSettings>(_appSettingsBox);
    _chatMessagesBoxInstance = await Hive.openBox<ChatMessage>(
      _chatMessagesBox,
    );

    // Initialize default settings if not exists
    if (_appSettingsBoxInstance.isEmpty) {
      await saveAppSettings(AppSettings());
    }
  }

  // Shortcut Keys CRUD operations
  static Future<void> saveShortcutKey(ShortcutKey shortcutKey) async {
    await _shortcutKeysBoxInstance.put(shortcutKey.id, shortcutKey);
  }

  static Future<ShortcutKey?> getShortcutKey(String id) async {
    return _shortcutKeysBoxInstance.get(id);
  }

  static Future<List<ShortcutKey>> getAllShortcutKeys() async {
    return _shortcutKeysBoxInstance.values.toList();
  }

  static Future<List<ShortcutKey>> searchShortcutKeys(String query) async {
    final allKeys = await getAllShortcutKeys();
    return allKeys
        .where(
          (key) =>
              key.name.toLowerCase().contains(query.toLowerCase()) ||
              key.description.toLowerCase().contains(query.toLowerCase()) ||
              key.tags.any(
                (tag) => tag.toLowerCase().contains(query.toLowerCase()),
              ),
        )
        .toList();
  }

  static Future<void> deleteShortcutKey(String id) async {
    await _shortcutKeysBoxInstance.delete(id);
  }

  static Future<void> clearAllShortcutKeys() async {
    await _shortcutKeysBoxInstance.clear();
  }

  // App Settings operations
  static Future<void> saveAppSettings(AppSettings settings) async {
    await _appSettingsBoxInstance.put('settings', settings);
  }

  static AppSettings getAppSettings() {
    return _appSettingsBoxInstance.get('settings') ?? AppSettings();
  }

  // Chat Messages operations
  static Future<void> saveChatMessage(ChatMessage message) async {
    await _chatMessagesBoxInstance.put(message.id, message);
  }

  static Future<List<ChatMessage>> getAllChatMessages() async {
    final messages = _chatMessagesBoxInstance.values.toList();
    messages.sort((a, b) => a.timestamp.compareTo(b.timestamp));
    return messages;
  }

  static Future<void> clearAllChatMessages() async {
    await _chatMessagesBoxInstance.clear();
  }

  static Future<void> deleteChatMessage(String id) async {
    await _chatMessagesBoxInstance.delete(id);
  }

  // Utility methods
  static Future<void> clearAllData() async {
    await _shortcutKeysBoxInstance.clear();
    await _chatMessagesBoxInstance.clear();
    // Keep app settings
  }

  static Future<int> getShortcutKeysCount() async {
    return _shortcutKeysBoxInstance.length;
  }

  static Future<int> getChatMessagesCount() async {
    return _chatMessagesBoxInstance.length;
  }

  static Future<void> close() async {
    await _shortcutKeysBoxInstance.close();
    await _appSettingsBoxInstance.close();
    await _chatMessagesBoxInstance.close();
  }
}

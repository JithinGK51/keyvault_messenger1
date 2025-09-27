import 'dart:convert';
import 'dart:io';
import 'package:archive/archive.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path/path.dart' as path;
import '../models/shortcut_key.dart';
import '../models/app_settings.dart';
import '../models/chat_message.dart';
import 'storage_service.dart';
import 'file_service.dart';

class ImportExportService {
  static const String _exportFileName = 'keyvault_backup';
  static const String _dataFileName = 'data.json';
  static const String _imagesFolder = 'images';
  static const String _filesFolder = 'files';

  // Export all data to JSON + ZIP
  static Future<String?> exportData() async {
    try {
      // Get all data from storage
      final shortcutKeys = await StorageService.getAllShortcutKeys();
      final appSettings = StorageService.getAppSettings();
      final chatMessages = await StorageService.getAllChatMessages();

      // Create export data structure
      final exportData = {
        'version': '1.0.0',
        'exportDate': DateTime.now().toIso8601String(),
        'appName': 'KeyVault Messenger',
        'shortcutKeys': shortcutKeys.map((key) => key.toJson()).toList(),
        'appSettings': appSettings.toJson(),
        'chatMessages': chatMessages.map((msg) => msg.toJson()).toList(),
      };

      // Create temporary directory for export
      final tempDir = await getTemporaryDirectory();
      final exportDir = Directory(path.join(tempDir.path, 'keyvault_export'));

      if (await exportDir.exists()) {
        await exportDir.delete(recursive: true);
      }
      await exportDir.create(recursive: true);

      // Write JSON data
      final jsonFile = File(path.join(exportDir.path, _dataFileName));
      await jsonFile.writeAsString(jsonEncode(exportData));

      // Copy images
      final imagesDir = Directory(path.join(exportDir.path, _imagesFolder));
      await imagesDir.create();

      for (final shortcutKey in shortcutKeys) {
        if (shortcutKey.imagePath != null &&
            shortcutKey.imagePath!.isNotEmpty) {
          final sourceImage = File(shortcutKey.imagePath!);
          if (await sourceImage.exists()) {
            final fileName = path.basename(shortcutKey.imagePath!);
            final destImage = File(path.join(imagesDir.path, fileName));
            await sourceImage.copy(destImage.path);
          }
        }
      }

      // Copy files
      final filesDir = Directory(path.join(exportDir.path, _filesFolder));
      await filesDir.create();

      for (final shortcutKey in shortcutKeys) {
        if (shortcutKey.filePath != null && shortcutKey.filePath!.isNotEmpty) {
          final sourceFile = File(shortcutKey.filePath!);
          if (await sourceFile.exists()) {
            final fileName = path.basename(shortcutKey.filePath!);
            final destFile = File(path.join(filesDir.path, fileName));
            await sourceFile.copy(destFile.path);
          }
        }
      }

      // Create ZIP archive
      final archive = Archive();

      // Add JSON data
      final jsonData = await jsonFile.readAsBytes();
      archive.addFile(ArchiveFile(_dataFileName, jsonData.length, jsonData));

      // Add images
      if (await imagesDir.exists()) {
        await for (final entity in imagesDir.list(recursive: true)) {
          if (entity is File) {
            final relativePath = path.relative(
              entity.path,
              from: exportDir.path,
            );
            final fileData = await entity.readAsBytes();
            archive.addFile(
              ArchiveFile(relativePath, fileData.length, fileData),
            );
          }
        }
      }

      // Add files
      if (await filesDir.exists()) {
        await for (final entity in filesDir.list(recursive: true)) {
          if (entity is File) {
            final relativePath = path.relative(
              entity.path,
              from: exportDir.path,
            );
            final fileData = await entity.readAsBytes();
            archive.addFile(
              ArchiveFile(relativePath, fileData.length, fileData),
            );
          }
        }
      }

      // Encode ZIP
      final zipEncoder = ZipEncoder();
      final zipData = zipEncoder.encode(archive);

      if (zipData == null) {
        throw Exception('Failed to create ZIP archive');
      }

      // Save ZIP file
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final zipFileName = '${_exportFileName}_$timestamp.zip';
      final zipFile = File(path.join(tempDir.path, zipFileName));
      await zipFile.writeAsBytes(zipData);

      // Share the ZIP file
      await Share.shareXFiles([
        XFile(zipFile.path),
      ], text: 'KeyVault Messenger Backup - $timestamp');

      // Clean up temporary directory
      await exportDir.delete(recursive: true);

      return zipFile.path;
    } catch (e) {
      // print('Export error: $e');
      return null;
    }
  }

  // Import data from JSON + ZIP
  static Future<bool> importData() async {
    try {
      // Pick ZIP file
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['zip'],
        allowMultiple: false,
      );

      if (result == null || result.files.isEmpty) {
        return false;
      }

      final zipFile = File(result.files.first.path!);
      if (!await zipFile.exists()) {
        return false;
      }

      // Read ZIP file
      final zipData = await zipFile.readAsBytes();
      final archive = ZipDecoder().decodeBytes(zipData);

      // Extract to temporary directory
      final tempDir = await getTemporaryDirectory();
      final importDir = Directory(path.join(tempDir.path, 'keyvault_import'));

      if (await importDir.exists()) {
        await importDir.delete(recursive: true);
      }
      await importDir.create(recursive: true);

      // Extract files
      for (final file in archive) {
        if (file.isFile) {
          final filePath = path.join(importDir.path, file.name);
          final fileDir = Directory(path.dirname(filePath));
          if (!await fileDir.exists()) {
            await fileDir.create(recursive: true);
          }
          await File(filePath).writeAsBytes(file.content as List<int>);
        }
      }

      // Read JSON data
      final jsonFile = File(path.join(importDir.path, _dataFileName));
      if (!await jsonFile.exists()) {
        throw Exception('Invalid backup file: data.json not found');
      }

      final jsonString = await jsonFile.readAsString();
      final importData = jsonDecode(jsonString) as Map<String, dynamic>;

      // Validate version
      final version = importData['version'] as String?;
      if (version == null || !version.startsWith('1.0')) {
        throw Exception('Unsupported backup version: $version');
      }

      // Import shortcut keys
      final shortcutKeysData =
          importData['shortcutKeys'] as List<dynamic>? ?? [];
      final importedShortcutKeys = <ShortcutKey>[];

      for (final keyData in shortcutKeysData) {
        try {
          var shortcutKey = ShortcutKey.fromJson(
            keyData as Map<String, dynamic>,
          );

          // Handle image path
          if (shortcutKey.imagePath != null &&
              shortcutKey.imagePath!.isNotEmpty) {
            final imageFileName = path.basename(shortcutKey.imagePath!);
            final sourceImage = File(
              path.join(importDir.path, _imagesFolder, imageFileName),
            );

            if (await sourceImage.exists()) {
              final newImagePath = await FileService.copyImageToAppDirectory(
                sourceImage.path,
              );
              shortcutKey = shortcutKey.copyWith(imagePath: newImagePath);
            }
          }

          // Handle file path
          if (shortcutKey.filePath != null &&
              shortcutKey.filePath!.isNotEmpty) {
            final fileName = path.basename(shortcutKey.filePath!);
            final sourceFile = File(
              path.join(importDir.path, _filesFolder, fileName),
            );

            if (await sourceFile.exists()) {
              final newFilePath = await FileService.copyFileToAppDirectory(
                sourceFile.path,
              );
              shortcutKey = shortcutKey.copyWith(filePath: newFilePath);
            }
          }

          importedShortcutKeys.add(shortcutKey);
        } catch (e) {
          // print('Error importing shortcut key: $e');
          // Continue with other keys
        }
      }

      // Import app settings
      final appSettingsData =
          importData['appSettings'] as Map<String, dynamic>?;
      if (appSettingsData != null) {
        try {
          final appSettings = AppSettings.fromJson(appSettingsData);
          await StorageService.saveAppSettings(appSettings);
        } catch (e) {
          // print('Error importing app settings: $e');
          // Continue without settings
        }
      }

      // Import chat messages
      final chatMessagesData =
          importData['chatMessages'] as List<dynamic>? ?? [];
      final importedChatMessages = <ChatMessage>[];

      for (final msgData in chatMessagesData) {
        try {
          final chatMessage = ChatMessage.fromJson(
            msgData as Map<String, dynamic>,
          );
          importedChatMessages.add(chatMessage);
        } catch (e) {
          // print('Error importing chat message: $e');
          // Continue with other messages
        }
      }

      // Save imported data to storage
      for (final shortcutKey in importedShortcutKeys) {
        await StorageService.saveShortcutKey(shortcutKey);
      }

      for (final chatMessage in importedChatMessages) {
        await StorageService.saveChatMessage(chatMessage);
      }

      // Clean up temporary directory
      await importDir.delete(recursive: true);

      return true;
    } catch (e) {
      // print('Import error: $e');
      return false;
    }
  }

  // Export only shortcut keys (lightweight export)
  static Future<String?> exportShortcutKeys() async {
    try {
      final shortcutKeys = await StorageService.getAllShortcutKeys();

      final exportData = {
        'version': '1.0.0',
        'exportDate': DateTime.now().toIso8601String(),
        'type': 'shortcut_keys_only',
        'shortcutKeys': shortcutKeys.map((key) => key.toJson()).toList(),
      };

      final jsonString = jsonEncode(exportData);
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = 'keyvault_shortcuts_$timestamp.json';

      // Save to temporary directory
      final tempDir = await getTemporaryDirectory();
      final jsonFile = File(path.join(tempDir.path, fileName));
      await jsonFile.writeAsString(jsonString);

      // Share the JSON file
      await Share.shareXFiles([
        XFile(jsonFile.path),
      ], text: 'KeyVault Messenger Shortcuts - $timestamp');

      return jsonFile.path;
    } catch (e) {
      // print('Export shortcuts error: $e');
      return null;
    }
  }

  // Import only shortcut keys from JSON
  static Future<bool> importShortcutKeys() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
        allowMultiple: false,
      );

      if (result == null || result.files.isEmpty) {
        return false;
      }

      final jsonFile = File(result.files.first.path!);
      if (!await jsonFile.exists()) {
        return false;
      }

      final jsonString = await jsonFile.readAsString();
      final importData = jsonDecode(jsonString) as Map<String, dynamic>;

      // Validate version and type
      final version = importData['version'] as String?;
      if (version == null || !version.startsWith('1.0')) {
        throw Exception('Unsupported backup version: $version');
      }

      final type = importData['type'] as String?;
      if (type != 'shortcut_keys_only') {
        throw Exception('Invalid file type: expected shortcut_keys_only');
      }

      // Import shortcut keys
      final shortcutKeysData =
          importData['shortcutKeys'] as List<dynamic>? ?? [];
      final importedShortcutKeys = <ShortcutKey>[];

      for (final keyData in shortcutKeysData) {
        try {
          final shortcutKey = ShortcutKey.fromJson(
            keyData as Map<String, dynamic>,
          );
          importedShortcutKeys.add(shortcutKey);
        } catch (e) {
          // print('Error importing shortcut key: $e');
          // Continue with other keys
        }
      }

      // Save imported shortcut keys
      for (final shortcutKey in importedShortcutKeys) {
        await StorageService.saveShortcutKey(shortcutKey);
      }

      return true;
    } catch (e) {
      // print('Import shortcuts error: $e');
      return false;
    }
  }

  // Get export statistics
  static Future<Map<String, dynamic>> getExportStats() async {
    try {
      final shortcutKeys = await StorageService.getAllShortcutKeys();
      final chatMessages = await StorageService.getAllChatMessages();

      int imageCount = 0;
      int fileCount = 0;
      int totalImageSize = 0;
      int totalFileSize = 0;

      for (final key in shortcutKeys) {
        if (key.imagePath != null && key.imagePath!.isNotEmpty) {
          final imageFile = File(key.imagePath!);
          if (await imageFile.exists()) {
            imageCount++;
            totalImageSize += await imageFile.length();
          }
        }

        if (key.filePath != null && key.filePath!.isNotEmpty) {
          final file = File(key.filePath!);
          if (await file.exists()) {
            fileCount++;
            totalFileSize += await file.length();
          }
        }
      }

      return {
        'shortcutKeysCount': shortcutKeys.length,
        'chatMessagesCount': chatMessages.length,
        'imagesCount': imageCount,
        'filesCount': fileCount,
        'totalImageSize': totalImageSize,
        'totalFileSize': totalFileSize,
        'totalSize': totalImageSize + totalFileSize,
      };
    } catch (e) {
      // print('Error getting export stats: $e');
      return {};
    }
  }

  // Format file size for display
  static String formatFileSize(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    }
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }
}

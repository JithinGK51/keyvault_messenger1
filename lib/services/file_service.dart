import 'dart:io';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:open_filex/open_filex.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path/path.dart' as path;

class FileService {
  static const String _imagesFolder = 'images';
  static const String _filesFolder = 'files';

  // Get app documents directory
  static Future<Directory> getAppDocumentsDirectory() async {
    final directory = await getApplicationDocumentsDirectory();
    final appDir = Directory(path.join(directory.path, 'KeyVaultMessenger'));
    if (!await appDir.exists()) {
      await appDir.create(recursive: true);
    }
    return appDir;
  }

  // Get images directory
  static Future<Directory> getImagesDirectory() async {
    final appDir = await getAppDocumentsDirectory();
    final imagesDir = Directory(path.join(appDir.path, _imagesFolder));
    if (!await imagesDir.exists()) {
      await imagesDir.create(recursive: true);
    }
    return imagesDir;
  }

  // Get files directory
  static Future<Directory> getFilesDirectory() async {
    final appDir = await getAppDocumentsDirectory();
    final filesDir = Directory(path.join(appDir.path, _filesFolder));
    if (!await filesDir.exists()) {
      await filesDir.create(recursive: true);
    }
    return filesDir;
  }

  // Pick image from gallery or camera
  static Future<String?> pickImage() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: false,
      );

      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        if (file.path != null) {
          return await copyImageToAppDirectory(file.path!);
        }
      }
      return null;
    } catch (e) {
      // print('Error picking image: $e');
      return null;
    }
  }

  // Pick file (any type)
  static Future<String?> pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(allowMultiple: false);

      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        if (file.path != null) {
          return await copyFileToAppDirectory(file.path!);
        }
      }
      return null;
    } catch (e) {
      // print('Error picking file: $e');
      return null;
    }
  }

  // Copy image to app directory
  static Future<String> copyImageToAppDirectory(String sourcePath) async {
    final imagesDir = await getImagesDirectory();
    final fileName = path.basename(sourcePath);
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final newFileName = '${timestamp}_$fileName';
    final destinationPath = path.join(imagesDir.path, newFileName);

    await File(sourcePath).copy(destinationPath);
    return destinationPath;
  }

  // Copy file to app directory
  static Future<String> copyFileToAppDirectory(String sourcePath) async {
    final filesDir = await getFilesDirectory();
    final fileName = path.basename(sourcePath);
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final newFileName = '${timestamp}_$fileName';
    final destinationPath = path.join(filesDir.path, newFileName);

    await File(sourcePath).copy(destinationPath);
    return destinationPath;
  }

  // Save image from bytes
  static Future<String> saveImageFromBytes(
    Uint8List bytes,
    String fileName,
  ) async {
    final imagesDir = await getImagesDirectory();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final newFileName = '${timestamp}_$fileName';
    final filePath = path.join(imagesDir.path, newFileName);

    final file = File(filePath);
    await file.writeAsBytes(bytes);
    return filePath;
  }

  // Save file from bytes
  static Future<String> saveFileFromBytes(
    Uint8List bytes,
    String fileName,
  ) async {
    final filesDir = await getFilesDirectory();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final newFileName = '${timestamp}_$fileName';
    final filePath = path.join(filesDir.path, newFileName);

    final file = File(filePath);
    await file.writeAsBytes(bytes);
    return filePath;
  }

  // Download file to device storage
  static Future<bool> downloadFileToDevice(
    String filePath,
    String fileName,
  ) async {
    try {
      // Request storage permission
      final status = await Permission.storage.request();
      if (!status.isGranted) {
        return false;
      }

      // Get downloads directory
      Directory? downloadsDir;
      if (Platform.isAndroid) {
        downloadsDir = Directory('/storage/emulated/0/Download');
      } else if (Platform.isIOS) {
        downloadsDir = await getApplicationDocumentsDirectory();
      }

      if (downloadsDir != null) {
        final destinationPath = path.join(downloadsDir.path, fileName);
        await File(filePath).copy(destinationPath);
        return true;
      }
      return false;
    } catch (e) {
      // print('Error downloading file: $e');
      return false;
    }
  }

  // Share file
  static Future<void> shareFile(String filePath, {String? text}) async {
    try {
      await Share.shareXFiles([XFile(filePath)], text: text);
    } catch (e) {
      // print('Error sharing file: $e');
    }
  }

  // Open file
  static Future<void> openFile(String filePath) async {
    try {
      await OpenFilex.open(filePath);
    } catch (e) {
      // print('Error opening file: $e');
    }
  }

  // Delete file
  static Future<bool> deleteFile(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
        return true;
      }
      return false;
    } catch (e) {
      // print('Error deleting file: $e');
      return false;
    }
  }

  // Get file size
  static Future<int> getFileSize(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        return await file.length();
      }
      return 0;
    } catch (e) {
      // print('Error getting file size: $e');
      return 0;
    }
  }

  // Get file extension
  static String getFileExtension(String filePath) {
    return path.extension(filePath).toLowerCase();
  }

  // Check if file exists
  static Future<bool> fileExists(String filePath) async {
    try {
      return await File(filePath).exists();
    } catch (e) {
      return false;
    }
  }

  // Get file name from path
  static String getFileName(String filePath) {
    return path.basename(filePath);
  }

  // Get file name without extension
  static String getFileNameWithoutExtension(String filePath) {
    return path.basenameWithoutExtension(filePath);
  }

  // Format file size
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

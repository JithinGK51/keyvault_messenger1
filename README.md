# 🔐 KeyVault Messenger

[![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev/)
[![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev/)
[![License](https://img.shields.io/badge/License-MIT-green.svg?style=for-the-badge)](LICENSE)
[![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS%20%7C%20Web%20%7C%20Windows-blue?style=for-the-badge)](https://flutter.dev/)

> A modern Flutter application inspired by WhatsApp UI that manages Shortcut Keys with advanced customization, local file storage, import/export functionality, and professional animations.

## 📱 Screenshots

<div align="center">
  <img src="assets/screenshots/home_screen.png" alt="Home Screen" width="200"/>
  <img src="assets/screenshots/create_shortcut.png" alt="Create Shortcut" width="200"/>
  <img src="assets/screenshots/settings.png" alt="Settings" width="200"/>
  <img src="assets/screenshots/import_export.png" alt="Import/Export" width="200"/>
</div>

## ✨ Features

### 🏠 **Home Screen**
- **WhatsApp-style UI** with modern gradient design
- **Floating Action Button** for creating shortcut keys
- **Smart Typing Suggestions** that display related shortcut keys
- **Chat Area** displaying shortcut keys with descriptions, images, and files
- **Message Actions**: Download, Share, Save, Copy
- **Clear Screen** functionality to wipe all messages

### 🔧 **Create/Edit Shortcut Keys**
- **Rich Content Support**: Name, description (70,000+ words), images, and files
- **File Upload**: Support for ZIP, PDF, and other file types
- **Image Upload**: High-quality image support
- **Form Validation**: Comprehensive input validation
- **Success/Error Feedback**: Toast notifications

### 📋 **Sub Menu Screen**
- **Alphabetical Listing** of all shortcut keys
- **Search Functionality** with real-time filtering
- **Quick Access** to all saved shortcuts

### ⚙️ **Settings & Customization**
- **20+ Color Themes**: Extensive color customization
- **5 Built-in Themes**: Kali Linux, Hacker, Default, Dark, Light
- **20+ Google Fonts**: Professional typography options
- **Background Customization**: Image and video backgrounds
- **Font Size Control**: Adjustable text scaling

### 📚 **Shortcut Library**
- **Grid/List View**: Multiple display options
- **Search & Filter**: Advanced filtering capabilities
- **File Management**: Download, share, and copy options
- **Bulk Operations**: Manage multiple shortcuts

### 📤 **Import/Export System**
- **Complete Backup**: JSON + ZIP format with all files
- **Selective Export**: Shortcut keys only (JSON)
- **Data Restoration**: Full import with file recovery
- **Statistics**: Export data overview
- **Cross-Platform**: Works on all supported platforms

## 🛠️ **Technical Stack**

### **Core Technologies**
- **Flutter 3.x**: Cross-platform UI framework
- **Dart 3.x**: Programming language
- **BLoC Pattern**: State management
- **Provider**: Dependency injection

### **Key Dependencies**
```yaml
# State Management
flutter_bloc: ^8.1.6
provider: ^6.1.2

# Animations
animations: ^2.0.11
flutter_staggered_animations: ^1.1.1
lottie: ^3.1.2

# File & Storage
file_picker: ^8.1.2
path_provider: ^2.1.4
share_plus: ^10.0.2
hive: ^2.2.3
sqflite: ^2.3.3+1

# UI & Theming
google_fonts: ^6.2.1
material_color_utilities: ^0.11.1

# Media & Files
image_picker: ^1.1.2
video_player: ^2.9.2
cached_network_image: ^3.4.1

# JSON & Export
json_serializable: ^6.9.0
archive: ^3.6.1

# Utilities
uuid: ^4.5.1
path: ^1.9.0
```

## 🚀 **Getting Started**

### **Prerequisites**
- Flutter SDK (3.0 or higher)
- Dart SDK (3.0 or higher)
- Android Studio / VS Code
- Git

### **Installation**

1. **Clone the repository**
   ```bash
   git clone https://github.com/JithinGK51/keyvault_messenger1.git
   cd keyvault_messenger1
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Generate code**
   ```bash
   flutter packages pub run build_runner build --delete-conflicting-outputs
   ```

4. **Run the application**
   ```bash
   # For Android
   flutter run

   # For Web
   flutter run -d chrome

   # For iOS (macOS only)
   flutter run -d ios
   ```

## 📁 **Project Structure**

```
lib/
├── bloc/                    # State management
│   └── app_bloc.dart
├── models/                  # Data models
│   ├── app_theme.dart
│   ├── app_settings.dart
│   ├── chat_message.dart
│   ├── shortcut_key.dart
│   └── adapters.dart
├── screens/                 # UI screens
│   ├── home_screen.dart
│   ├── create_shortcut_screen.dart
│   ├── submenu_screen.dart
│   ├── settings_screen.dart
│   ├── shortcut_library_screen.dart
│   └── import_export_screen.dart
├── services/                # Business logic
│   ├── storage_service.dart
│   ├── file_service.dart
│   ├── theme_service.dart
│   └── import_export_service.dart
├── widgets/                 # Reusable widgets
│   ├── chat_message_widget.dart
│   ├── typing_section_widget.dart
│   ├── shortcut_suggestions_widget.dart
│   ├── animated_button.dart
│   └── ...
├── utils/                   # Utilities
│   └── color_converter.dart
└── main.dart               # App entry point
```

## 🎨 **Theming System**

### **Built-in Themes**
- **Default**: Clean, modern design
- **Dark**: Dark mode with high contrast
- **Light**: Bright, minimal interface
- **Kali Linux**: Terminal-inspired theme
- **Hacker**: Matrix-style green theme

### **Customization Options**
- **20+ Colors**: Extensive color palette
- **20+ Fonts**: Google Fonts integration
- **Background Images**: Custom wallpapers
- **Font Scaling**: Adjustable text sizes

## 📊 **Data Management**

### **Local Storage**
- **Hive**: Fast, lightweight database
- **SQLite**: Relational data storage
- **File System**: Media and document storage

### **Import/Export**
- **JSON Format**: Structured data export
- **ZIP Archives**: Complete backup with files
- **Cross-Platform**: Compatible across devices

## 🔧 **Development**

### **Code Generation**
```bash
# Generate model files
flutter packages pub run build_runner build

# Watch for changes
flutter packages pub run build_runner watch
```

### **Testing**
```bash
# Run unit tests
flutter test

# Run integration tests
flutter test integration_test/
```

### **Building**
```bash
# Android APK
flutter build apk --release

# iOS (macOS only)
flutter build ios --release

# Web
flutter build web --release
```

## 📱 **Platform Support**

| Platform | Status | Notes |
|----------|--------|-------|
| Android | ✅ Supported | API 21+ |
| iOS | ✅ Supported | iOS 11+ |
| Web | ✅ Supported | Modern browsers |
| Windows | ✅ Supported | Windows 10+ |
| macOS | ✅ Supported | macOS 10.14+ |
| Linux | ✅ Supported | Ubuntu 18.04+ |

## 🤝 **Contributing**

We welcome contributions! Please see our [Contributing Guide](CONTRIBUTING.md) for details.

### **Development Workflow**
1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

### **Code Style**
- Follow [Dart Style Guide](https://dart.dev/guides/language/effective-dart/style)
- Use meaningful variable names
- Add comments for complex logic
- Maintain test coverage

## 📄 **License**

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 👨‍💻 **Author**

**Jithin GK**
- GitHub: [@JithinGK51](https://github.com/JithinGK51)
- Email: [Your Email]

## 🙏 **Acknowledgments**

- Flutter team for the amazing framework
- Google Fonts for typography
- All open-source contributors
- WhatsApp for UI inspiration

## 📈 **Roadmap**

### **Version 2.0**
- [ ] Cloud synchronization
- [ ] Multi-user support
- [ ] Advanced search filters
- [ ] Plugin system
- [ ] API integration

### **Version 2.1**
- [ ] Voice notes
- [ ] Video attachments
- [ ] Advanced animations
- [ ] Custom themes
- [ ] Export to PDF

## 🐛 **Bug Reports**

Found a bug? Please [open an issue](https://github.com/JithinGK51/keyvault_messenger1/issues) with:
- Detailed description
- Steps to reproduce
- Expected vs actual behavior
- Screenshots if applicable

## 💡 **Feature Requests**

Have an idea? We'd love to hear it! [Submit a feature request](https://github.com/JithinGK51/keyvault_messenger1/issues).

---

<div align="center">
  <p>Made with ❤️ using Flutter</p>
  <p>⭐ Star this repository if you found it helpful!</p>
</div>
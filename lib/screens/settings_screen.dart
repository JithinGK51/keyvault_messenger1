import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/theme_service.dart';
import '../widgets/settings_tile.dart';
import '../widgets/theme_selector_widget.dart';
import '../widgets/font_selector_widget.dart';
import '../widgets/color_selector_widget.dart';
import 'shortcut_library_screen.dart';
import 'import_export_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeService = Provider.of<ThemeService>(context);

    return Scaffold(
      backgroundColor: themeService.currentTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: themeService.currentTheme.primaryColor,
        foregroundColor: themeService.currentTheme.textColor,
        elevation: 0,
        title: const Text('Settings'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Appearance Section
                _buildSectionHeader('Appearance', themeService),
                const SizedBox(height: 16),

                SettingsTile(
                  icon: Icons.palette,
                  title: 'Theme',
                  subtitle: themeService.currentTheme.name,
                  onTap: () => _showThemeSelector(context),
                ),

                SettingsTile(
                  icon: Icons.font_download,
                  title: 'Font Family',
                  subtitle: themeService.currentFontFamily,
                  onTap: () => _showFontSelector(context),
                ),

                SettingsTile(
                  icon: Icons.color_lens,
                  title: 'Accent Color',
                  subtitle: 'Customize app colors',
                  onTap: () => _showColorSelector(context),
                ),

                SettingsTile(
                  icon: Icons.photo,
                  title: 'Background Image',
                  subtitle: 'Set custom background',
                  onTap: () => _showBackgroundSelector(context),
                ),

                const SizedBox(height: 32),

                // Shortcut Management Section
                _buildSectionHeader('Shortcut Management', themeService),
                const SizedBox(height: 16),

                SettingsTile(
                  icon: Icons.library_books,
                  title: 'Shortcut Library',
                  subtitle: 'View all your shortcuts',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ShortcutLibraryScreen(),
                      ),
                    );
                  },
                ),

                SettingsTile(
                  icon: Icons.import_export,
                  title: 'Import/Export',
                  subtitle: 'Backup and restore data',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ImportExportScreen(),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 32),

                // App Settings Section
                _buildSectionHeader('App Settings', themeService),
                const SizedBox(height: 16),

                SettingsTile(
                  icon: Icons.animation,
                  title: 'Animations',
                  subtitle:
                      themeService.animationsEnabled ? 'Enabled' : 'Disabled',
                  trailing: Switch(
                    value: themeService.animationsEnabled,
                    onChanged: (value) {
                      themeService.setEnableAnimations(value);
                    },
                  ),
                ),

                SettingsTile(
                  icon: Icons.vibration,
                  title: 'Haptic Feedback',
                  subtitle:
                      themeService.hapticFeedbackEnabled
                          ? 'Enabled'
                          : 'Disabled',
                  trailing: Switch(
                    value: themeService.hapticFeedbackEnabled,
                    onChanged: (value) {
                      themeService.setEnableHapticFeedback(value);
                    },
                  ),
                ),

                SettingsTile(
                  icon: Icons.volume_up,
                  title: 'Sound Effects',
                  subtitle:
                      themeService.soundEffectsEnabled ? 'Enabled' : 'Disabled',
                  trailing: Switch(
                    value: themeService.soundEffectsEnabled,
                    onChanged: (value) {
                      themeService.setEnableSoundEffects(value);
                    },
                  ),
                ),

                SettingsTile(
                  icon: Icons.save,
                  title: 'Auto Save',
                  subtitle:
                      themeService.autoSaveEnabled ? 'Enabled' : 'Disabled',
                  trailing: Switch(
                    value: themeService.autoSaveEnabled,
                    onChanged: (value) {
                      themeService.setAutoSave(value);
                    },
                  ),
                ),

                const SizedBox(height: 32),

                // About Section
                _buildSectionHeader('About', themeService),
                const SizedBox(height: 16),

                SettingsTile(
                  icon: Icons.privacy_tip,
                  title: 'Privacy Policy',
                  subtitle: 'Read our privacy policy',
                  onTap: () => _showPrivacyPolicy(context),
                ),

                SettingsTile(
                  icon: Icons.description,
                  title: 'Terms & Conditions',
                  subtitle: 'Read our terms and conditions',
                  onTap: () => _showTermsAndConditions(context),
                ),

                SettingsTile(
                  icon: Icons.info,
                  title: 'App Version',
                  subtitle: '1.0.0',
                  onTap: null,
                ),

                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, ThemeService themeService) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: themeService.currentTheme.textColor,
      ),
    );
  }

  void _showThemeSelector(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const ThemeSelectorWidget(),
    );
  }

  void _showFontSelector(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const FontSelectorWidget(),
    );
  }

  void _showColorSelector(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const ColorSelectorWidget(),
    );
  }

  void _showBackgroundSelector(BuildContext context) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Background Image'),
            content: const Text(
              'Background image selection will be implemented in the next update.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('OK'),
              ),
            ],
          ),
    );
  }

  void _showPrivacyPolicy(BuildContext context) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Privacy Policy'),
            content: const SingleChildScrollView(
              child: Text(
                'This app respects your privacy and does not collect any personal data. '
                'All your shortcut keys and data are stored locally on your device. '
                'We do not share your information with third parties.',
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('OK'),
              ),
            ],
          ),
    );
  }

  void _showTermsAndConditions(BuildContext context) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Terms & Conditions'),
            content: const SingleChildScrollView(
              child: Text(
                'By using this app, you agree to use it responsibly and not for any illegal purposes. '
                'The app is provided "as is" without any warranties. '
                'You are responsible for backing up your data.',
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('OK'),
              ),
            ],
          ),
    );
  }
}

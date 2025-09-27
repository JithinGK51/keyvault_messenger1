import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../bloc/app_bloc.dart';
import '../services/theme_service.dart';
import '../services/import_export_service.dart';
import '../widgets/animated_button.dart';

class ImportExportScreen extends StatefulWidget {
  const ImportExportScreen({super.key});

  @override
  State<ImportExportScreen> createState() => _ImportExportScreenState();
}

class _ImportExportScreenState extends State<ImportExportScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  bool _isExporting = false;
  bool _isImporting = false;
  Map<String, dynamic> _exportStats = {};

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
    _loadExportStats();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadExportStats() async {
    final stats = await ImportExportService.getExportStats();
    if (mounted) {
      setState(() {
        _exportStats = stats;
      });
    }
  }

  Future<void> _exportAllData() async {
    setState(() {
      _isExporting = true;
    });

    try {
      final result = await ImportExportService.exportData();
      if (result != null) {
        _showSuccessSnackBar('Data exported successfully!');
      } else {
        _showErrorSnackBar('Failed to export data');
      }
    } catch (e) {
      _showErrorSnackBar('Export error: $e');
    } finally {
      setState(() {
        _isExporting = false;
      });
    }
  }

  Future<void> _exportShortcutKeys() async {
    setState(() {
      _isExporting = true;
    });

    try {
      final result = await ImportExportService.exportShortcutKeys();
      if (result != null) {
        _showSuccessSnackBar('Shortcut keys exported successfully!');
      } else {
        _showErrorSnackBar('Failed to export shortcut keys');
      }
    } catch (e) {
      _showErrorSnackBar('Export error: $e');
    } finally {
      setState(() {
        _isExporting = false;
      });
    }
  }

  Future<void> _importAllData() async {
    setState(() {
      _isImporting = true;
    });

    try {
      final success = await ImportExportService.importData();
      if (success) {
        if (mounted) {
          _showSuccessSnackBar('Data imported successfully!');
          // Refresh the app state
          context.read<AppBloc>().add(DataImported());
          // Refresh stats
          _loadExportStats();
        }
      } else {
        _showErrorSnackBar('Failed to import data');
      }
    } catch (e) {
      _showErrorSnackBar('Import error: $e');
    } finally {
      setState(() {
        _isImporting = false;
      });
    }
  }

  Future<void> _importShortcutKeys() async {
    setState(() {
      _isImporting = true;
    });

    try {
      final success = await ImportExportService.importShortcutKeys();
      if (success) {
        if (mounted) {
          _showSuccessSnackBar('Shortcut keys imported successfully!');
          // Refresh the app state
          context.read<AppBloc>().add(DataImported());
          // Refresh stats
          _loadExportStats();
        }
      } else {
        _showErrorSnackBar('Failed to import shortcut keys');
      }
    } catch (e) {
      _showErrorSnackBar('Import error: $e');
    } finally {
      setState(() {
        _isImporting = false;
      });
    }
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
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
        title: const Text('Import/Export'),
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
                // Export Statistics
                _buildStatsSection(themeService),

                const SizedBox(height: 32),

                // Export Section
                _buildExportSection(themeService),

                const SizedBox(height: 32),

                // Import Section
                _buildImportSection(themeService),

                const SizedBox(height: 32),

                // Help Section
                _buildHelpSection(themeService),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatsSection(ThemeService themeService) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: themeService.currentTheme.surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: themeService.currentTheme.textColor.withValues(alpha: 0.1),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.analytics,
                color: themeService.currentTheme.accentColor,
                size: 24,
              ),
              const SizedBox(width: 12),
              Text(
                'Data Statistics',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: themeService.currentTheme.textColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildStatRow(
            'Shortcut Keys',
            '${_exportStats['shortcutKeysCount'] ?? 0}',
            Icons.keyboard,
            themeService,
          ),
          _buildStatRow(
            'Chat Messages',
            '${_exportStats['chatMessagesCount'] ?? 0}',
            Icons.chat,
            themeService,
          ),
          _buildStatRow(
            'Images',
            '${_exportStats['imagesCount'] ?? 0}',
            Icons.image,
            themeService,
          ),
          _buildStatRow(
            'Files',
            '${_exportStats['filesCount'] ?? 0}',
            Icons.attach_file,
            themeService,
          ),
          const Divider(),
          _buildStatRow(
            'Total Size',
            ImportExportService.formatFileSize(_exportStats['totalSize'] ?? 0),
            Icons.storage,
            themeService,
          ),
        ],
      ),
    );
  }

  Widget _buildStatRow(
    String label,
    String value,
    IconData icon,
    ThemeService themeService,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            icon,
            size: 16,
            color: themeService.currentTheme.textColor.withValues(alpha: 0.6),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              color: themeService.currentTheme.textColor.withValues(alpha: 0.8),
              fontSize: 14,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              color: themeService.currentTheme.textColor,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExportSection(ThemeService themeService) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Export Data',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: themeService.currentTheme.textColor,
          ),
        ),
        const SizedBox(height: 16),

        // Full Export
        _buildActionCard(
          title: 'Export All Data',
          subtitle: 'Export everything including images and files (ZIP)',
          icon: Icons.archive,
          onTap: _isExporting ? null : _exportAllData,
          isLoading: _isExporting,
          themeService: themeService,
        ),

        const SizedBox(height: 12),

        // Shortcut Keys Only
        _buildActionCard(
          title: 'Export Shortcut Keys Only',
          subtitle: 'Export only shortcut keys without files (JSON)',
          icon: Icons.keyboard,
          onTap: _isExporting ? null : _exportShortcutKeys,
          isLoading: _isExporting,
          themeService: themeService,
        ),
      ],
    );
  }

  Widget _buildImportSection(ThemeService themeService) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Import Data',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: themeService.currentTheme.textColor,
          ),
        ),
        const SizedBox(height: 16),

        // Full Import
        _buildActionCard(
          title: 'Import All Data',
          subtitle: 'Import from ZIP backup file',
          icon: Icons.unarchive,
          onTap: _isImporting ? null : _importAllData,
          isLoading: _isImporting,
          themeService: themeService,
        ),

        const SizedBox(height: 12),

        // Shortcut Keys Only
        _buildActionCard(
          title: 'Import Shortcut Keys Only',
          subtitle: 'Import from JSON file',
          icon: Icons.upload_file,
          onTap: _isImporting ? null : _importShortcutKeys,
          isLoading: _isImporting,
          themeService: themeService,
        ),
      ],
    );
  }

  Widget _buildActionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback? onTap,
    required bool isLoading,
    required ThemeService themeService,
  }) {
    return AnimatedButton(
      onPressed: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: themeService.currentTheme.surfaceColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: themeService.currentTheme.textColor.withValues(alpha: 0.1),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: themeService.currentTheme.accentColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child:
                  isLoading
                      ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            themeService.currentTheme.accentColor,
                          ),
                        ),
                      )
                      : Icon(
                        icon,
                        color: themeService.currentTheme.accentColor,
                        size: 24,
                      ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: themeService.currentTheme.textColor,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: themeService.currentTheme.textColor.withValues(alpha: 
                        0.7,
                      ),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            if (!isLoading)
              Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: themeService.currentTheme.textColor.withValues(alpha: 0.5),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildHelpSection(ThemeService themeService) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: themeService.currentTheme.surfaceColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: themeService.currentTheme.textColor.withValues(alpha: 0.1),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.help_outline,
                color: themeService.currentTheme.accentColor,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Help & Tips',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: themeService.currentTheme.textColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildHelpItem(
            '• Full export includes all data, images, and files',
            themeService,
          ),
          _buildHelpItem(
            '• Shortcut keys export is lightweight (JSON only)',
            themeService,
          ),
          _buildHelpItem(
            '• Import will merge with existing data',
            themeService,
          ),
          _buildHelpItem(
            '• Backup files are shared via system share dialog',
            themeService,
          ),
          _buildHelpItem(
            '• Supported formats: ZIP (full), JSON (shortcuts)',
            themeService,
          ),
        ],
      ),
    );
  }

  Widget _buildHelpItem(String text, ThemeService themeService) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Text(
        text,
        style: TextStyle(
          color: themeService.currentTheme.textColor.withValues(alpha: 0.8),
          fontSize: 14,
        ),
      ),
    );
  }
}

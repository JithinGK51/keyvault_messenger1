import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../bloc/app_bloc.dart';
import '../models/shortcut_key.dart';
import '../services/theme_service.dart';
import '../services/file_service.dart';
import '../widgets/animated_button.dart';

class CreateShortcutScreen extends StatefulWidget {
  final ShortcutKey? shortcutKey; // For editing existing shortcut

  const CreateShortcutScreen({super.key, this.shortcutKey});

  @override
  State<CreateShortcutScreen> createState() => _CreateShortcutScreenState();
}

class _CreateShortcutScreenState extends State<CreateShortcutScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  String? _imagePath;
  String? _filePath;
  String? _fileName;
  String? _fileType;
  bool _isLoading = false;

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

    // If editing existing shortcut, populate fields
    if (widget.shortcutKey != null) {
      _nameController.text = widget.shortcutKey!.name;
      _descriptionController.text = widget.shortcutKey!.description;
      _imagePath = widget.shortcutKey!.imagePath;
      _filePath = widget.shortcutKey!.filePath;
      _fileName = widget.shortcutKey!.fileName;
      _fileType = widget.shortcutKey!.fileType;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final imagePath = await FileService.pickImage();
      if (imagePath != null) {
        setState(() {
          _imagePath = imagePath;
        });
      }
    } catch (e) {
      _showErrorSnackBar('Failed to pick image: $e');
    }
  }

  Future<void> _pickFile() async {
    try {
      final filePath = await FileService.pickFile();
      if (filePath != null) {
        setState(() {
          _filePath = filePath;
          _fileName = FileService.getFileName(filePath);
          _fileType = FileService.getFileExtension(filePath);
        });
      }
    } catch (e) {
      _showErrorSnackBar('Failed to pick file: $e');
    }
  }

  Future<void> _saveShortcutKey() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final shortcutKey = ShortcutKey(
        id: widget.shortcutKey?.id ?? const Uuid().v4(),
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        imagePath: _imagePath,
        filePath: _filePath,
        fileName: _fileName,
        fileType: _fileType,
        createdAt: widget.shortcutKey?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
        tags: widget.shortcutKey?.tags ?? [],
        isFavorite: widget.shortcutKey?.isFavorite ?? false,
      );

      if (widget.shortcutKey != null) {
        context.read<AppBloc>().add(ShortcutKeyUpdated(shortcutKey));
      } else {
        context.read<AppBloc>().add(ShortcutKeyAdded(shortcutKey));
      }

      _showSuccessSnackBar(
        widget.shortcutKey != null
            ? 'Shortcut key updated successfully!'
            : 'Shortcut key created successfully!',
      );

      Navigator.pop(context);
    } catch (e) {
      _showErrorSnackBar('Failed to save shortcut key: $e');
    } finally {
      setState(() {
        _isLoading = false;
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
        title: Text(
          widget.shortcutKey != null
              ? 'Edit Shortcut Key'
              : 'Create Shortcut Key',
        ),
        actions: [
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name field
                  TextFormField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      labelText: 'Shortcut Key Name',
                      hintText: 'Enter shortcut key name',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      prefixIcon: const Icon(Icons.keyboard),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter a shortcut key name';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 24),

                  // Description field
                  TextFormField(
                    controller: _descriptionController,
                    decoration: InputDecoration(
                      labelText: 'Description',
                      hintText: 'Enter description (up to 70,000+ words)',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      prefixIcon: const Icon(Icons.description),
                    ),
                    maxLines: 8,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter a description';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 24),

                  // Image upload section
                  _buildImageSection(themeService),

                  const SizedBox(height: 24),

                  // File upload section
                  _buildFileSection(themeService),

                  const SizedBox(height: 32),

                  // Save button
                  AnimatedButton(
                    onPressed: _isLoading ? null : _saveShortcutKey,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        color: themeService.currentTheme.accentColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        widget.shortcutKey != null
                            ? 'Update Shortcut Key'
                            : 'Save Shortcut Key',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImageSection(ThemeService themeService) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Image Upload',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: themeService.currentTheme.textColor,
          ),
        ),
        const SizedBox(height: 12),
        GestureDetector(
          onTap: _pickImage,
          child: Container(
            width: double.infinity,
            height: 120,
            decoration: BoxDecoration(
              color: themeService.currentTheme.surfaceColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: themeService.currentTheme.textColor.withValues(
                  alpha: 0.2,
                ),
                width: 2,
                style: BorderStyle.solid,
              ),
            ),
            child:
                _imagePath != null
                    ? ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.network(
                        _imagePath!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return _buildImagePlaceholder(themeService);
                        },
                      ),
                    )
                    : _buildImagePlaceholder(themeService),
          ),
        ),
      ],
    );
  }

  Widget _buildImagePlaceholder(ThemeService themeService) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.add_photo_alternate,
          size: 40,
          color: themeService.currentTheme.textColor.withValues(alpha: 0.5),
        ),
        const SizedBox(height: 8),
        Text(
          'Tap to add image',
          style: TextStyle(
            color: themeService.currentTheme.textColor.withValues(alpha: 0.7),
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  Widget _buildFileSection(ThemeService themeService) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'File Upload (ZIP, PDF, etc.)',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: themeService.currentTheme.textColor,
          ),
        ),
        const SizedBox(height: 12),
        GestureDetector(
          onTap: _pickFile,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: themeService.currentTheme.surfaceColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: themeService.currentTheme.textColor.withValues(
                  alpha: 0.2,
                ),
                width: 2,
                style: BorderStyle.solid,
              ),
            ),
            child:
                _filePath != null
                    ? Row(
                      children: [
                        Icon(
                          _getFileIcon(_fileType ?? ''),
                          size: 32,
                          color: themeService.currentTheme.accentColor,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _fileName ?? 'File',
                                style: TextStyle(
                                  color: themeService.currentTheme.textColor,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (_fileType != null)
                                Text(
                                  _fileType!.toUpperCase(),
                                  style: TextStyle(
                                    color: themeService.currentTheme.textColor
                                        .withValues(alpha: 0.7),
                                    fontSize: 12,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () {
                            setState(() {
                              _filePath = null;
                              _fileName = null;
                              _fileType = null;
                            });
                          },
                        ),
                      ],
                    )
                    : Row(
                      children: [
                        Icon(
                          Icons.attach_file,
                          size: 32,
                          color: themeService.currentTheme.textColor.withValues(
                            alpha: 0.5,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Tap to add file',
                          style: TextStyle(
                            color: themeService.currentTheme.textColor
                                .withValues(alpha: 0.7),
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
          ),
        ),
      ],
    );
  }

  IconData _getFileIcon(String fileType) {
    switch (fileType.toLowerCase()) {
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'doc':
      case 'docx':
        return Icons.description;
      case 'zip':
      case 'rar':
        return Icons.archive;
      default:
        return Icons.insert_drive_file;
    }
  }
}

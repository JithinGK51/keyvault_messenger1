import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import '../bloc/app_bloc.dart';
import '../models/shortcut_key.dart';
import '../services/theme_service.dart';
import '../widgets/shortcut_key_card.dart';
import 'create_shortcut_screen.dart';

class ShortcutLibraryScreen extends StatefulWidget {
  const ShortcutLibraryScreen({super.key});

  @override
  State<ShortcutLibraryScreen> createState() => _ShortcutLibraryScreenState();
}

class _ShortcutLibraryScreenState extends State<ShortcutLibraryScreen>
    with TickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  
  String _searchQuery = '';
  bool _isGridView = true;

  @override
  void initState() {
    super.initState();
    
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    
    _animationController.forward();
    
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {
      _searchQuery = _searchController.text;
    });
  }

  List<ShortcutKey> _getFilteredShortcutKeys(List<ShortcutKey> shortcutKeys) {
    if (_searchQuery.isEmpty) {
      return shortcutKeys;
    }
    
    return shortcutKeys.where((key) =>
      key.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
      key.description.toLowerCase().contains(_searchQuery.toLowerCase()) ||
      key.tags.any((tag) => tag.toLowerCase().contains(_searchQuery.toLowerCase()))
    ).toList();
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
        title: const Text('Shortcut Library'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: Icon(_isGridView ? Icons.list : Icons.grid_view),
            onPressed: () {
              setState(() {
                _isGridView = !_isGridView;
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CreateShortcutScreen()),
              );
            },
          ),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Column(
          children: [
            // Search bar
            Container(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search shortcut keys...',
                  hintStyle: TextStyle(
                    color: themeService.currentTheme.textColor.withValues(alpha: 0.5),
                  ),
                  prefixIcon: Icon(
                    Icons.search,
                    color: themeService.currentTheme.textColor.withValues(alpha: 0.5),
                  ),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: Icon(
                            Icons.clear,
                            color: themeService.currentTheme.textColor.withValues(alpha: 0.5),
                          ),
                          onPressed: () {
                            _searchController.clear();
                          },
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: themeService.currentTheme.textColor.withValues(alpha: 0.2),
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: themeService.currentTheme.textColor.withValues(alpha: 0.2),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: themeService.currentTheme.accentColor,
                      width: 2,
                    ),
                  ),
                ),
                style: TextStyle(
                  color: themeService.currentTheme.textColor,
                ),
              ),
            ),
            
            // Shortcut keys grid/list
            Expanded(
              child: BlocBuilder<AppBloc, AppState>(
                builder: (context, state) {
                  if (state is AppLoading) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (state is AppLoaded) {
                    final filteredKeys = _getFilteredShortcutKeys(state.shortcutKeys);
                    
                    if (filteredKeys.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _searchQuery.isNotEmpty ? Icons.search_off : Icons.library_books,
                              size: 80,
                              color: themeService.currentTheme.textColor.withValues(alpha: 0.3),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _searchQuery.isNotEmpty 
                                  ? 'No shortcut keys found for "$_searchQuery"'
                                  : 'No shortcut keys yet',
                              style: TextStyle(
                                fontSize: 18,
                                color: themeService.currentTheme.textColor.withValues(alpha: 0.6),
                              ),
                            ),
                            const SizedBox(height: 8),
                            if (_searchQuery.isEmpty)
                              Text(
                                'Create your first shortcut key',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: themeService.currentTheme.textColor.withValues(alpha: 0.4),
                                ),
                              ),
                          ],
                        ),
                      );
                    }
                    
                    // Sort alphabetically
                    filteredKeys.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
                    
                    if (_isGridView) {
                      return GridView.builder(
                        padding: const EdgeInsets.all(16),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 0.8,
                        ),
                        itemCount: filteredKeys.length,
                        itemBuilder: (context, index) {
                          final shortcutKey = filteredKeys[index];
                          return ShortcutKeyCard(
                            shortcutKey: shortcutKey,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => CreateShortcutScreen(shortcutKey: shortcutKey),
                                ),
                              );
                            },
                            onDelete: () {
                              _showDeleteDialog(context, shortcutKey);
                            },
                          );
                        },
                      );
                    } else {
                      return ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: filteredKeys.length,
                        itemBuilder: (context, index) {
                          final shortcutKey = filteredKeys[index];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ShortcutKeyCard(
                              shortcutKey: shortcutKey,
                              isListTile: true,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => CreateShortcutScreen(shortcutKey: shortcutKey),
                                  ),
                                );
                              },
                              onDelete: () {
                                _showDeleteDialog(context, shortcutKey);
                              },
                            ),
                          );
                        },
                      );
                    }
                  } else if (state is AppError) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.error_outline,
                            size: 80,
                            color: Colors.red.withValues(alpha: 0.3),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Error: ${state.message}',
                            style: const TextStyle(fontSize: 16),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, ShortcutKey shortcutKey) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Shortcut Key'),
        content: Text('Are you sure you want to delete "${shortcutKey.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<AppBloc>().add(ShortcutKeyDeleted(shortcutKey.id));
              Navigator.pop(context);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

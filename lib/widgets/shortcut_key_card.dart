import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/shortcut_key.dart';
import '../services/theme_service.dart';

class ShortcutKeyCard extends StatelessWidget {
  final ShortcutKey shortcutKey;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final bool isListTile;

  const ShortcutKeyCard({
    super.key,
    required this.shortcutKey,
    required this.onTap,
    required this.onDelete,
    this.isListTile = false,
  });

  @override
  Widget build(BuildContext context) {
    final themeService = Provider.of<ThemeService>(context);
    
    if (isListTile) {
      return _buildListTile(context, themeService);
    } else {
      return _buildGridCard(context, themeService);
    }
  }

  Widget _buildGridCard(BuildContext context, ThemeService themeService) {
    return Container(
      decoration: BoxDecoration(
        color: themeService.currentTheme.surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: themeService.currentTheme.textColor.withValues(alpha: 0.1),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with icon and actions
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: themeService.currentTheme.accentColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.keyboard,
                        color: themeService.currentTheme.accentColor,
                        size: 20,
                      ),
                    ),
                    const Spacer(),
                    PopupMenuButton<String>(
                      icon: Icon(
                        Icons.more_vert,
                        color: themeService.currentTheme.textColor.withValues(alpha: 0.5),
                        size: 20,
                      ),
                      onSelected: (value) {
                        switch (value) {
                          case 'edit':
                            onTap();
                            break;
                          case 'delete':
                            onDelete();
                            break;
                        }
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              Icon(Icons.edit, size: 16),
                              SizedBox(width: 8),
                              Text('Edit'),
                            ],
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(Icons.delete, size: 16, color: Colors.red),
                              SizedBox(width: 8),
                              Text('Delete', style: TextStyle(color: Colors.red)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                
                const SizedBox(height: 12),
                
                // Title
                Text(
                  shortcutKey.name,
                  style: TextStyle(
                    color: themeService.currentTheme.textColor,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                
                const SizedBox(height: 8),
                
                // Description
                Expanded(
                  child: Text(
                    shortcutKey.description,
                    style: TextStyle(
                      color: themeService.currentTheme.textColor.withValues(alpha: 0.7),
                      fontSize: 14,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                
                const SizedBox(height: 12),
                
                // Footer with attachments and date
                Row(
                  children: [
                    if (shortcutKey.imagePath != null) ...[
                      Icon(
                        Icons.image,
                        size: 16,
                        color: themeService.currentTheme.textColor.withValues(alpha: 0.5),
                      ),
                      const SizedBox(width: 4),
                    ],
                    if (shortcutKey.filePath != null) ...[
                      Icon(
                        Icons.attach_file,
                        size: 16,
                        color: themeService.currentTheme.textColor.withValues(alpha: 0.5),
                      ),
                      const SizedBox(width: 4),
                    ],
                    const Spacer(),
                    Text(
                      _formatDate(shortcutKey.updatedAt),
                      style: TextStyle(
                        color: themeService.currentTheme.textColor.withValues(alpha: 0.5),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildListTile(BuildContext context, ThemeService themeService) {
    return Container(
      decoration: BoxDecoration(
        color: themeService.currentTheme.surfaceColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: themeService.currentTheme.textColor.withValues(alpha: 0.1),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Icon
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: themeService.currentTheme.accentColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.keyboard,
                    color: themeService.currentTheme.accentColor,
                    size: 24,
                  ),
                ),
                
                const SizedBox(width: 16),
                
                // Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        shortcutKey.name,
                        style: TextStyle(
                          color: themeService.currentTheme.textColor,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        shortcutKey.description,
                        style: TextStyle(
                          color: themeService.currentTheme.textColor.withValues(alpha: 0.7),
                          fontSize: 14,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          if (shortcutKey.imagePath != null) ...[
                            Icon(
                              Icons.image,
                              size: 16,
                              color: themeService.currentTheme.textColor.withValues(alpha: 0.5),
                            ),
                            const SizedBox(width: 4),
                          ],
                          if (shortcutKey.filePath != null) ...[
                            Icon(
                              Icons.attach_file,
                              size: 16,
                              color: themeService.currentTheme.textColor.withValues(alpha: 0.5),
                            ),
                            const SizedBox(width: 4),
                          ],
                          if (shortcutKey.tags.isNotEmpty) ...[
                            Icon(
                              Icons.label,
                              size: 16,
                              color: themeService.currentTheme.textColor.withValues(alpha: 0.5),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${shortcutKey.tags.length} tags',
                              style: TextStyle(
                                color: themeService.currentTheme.textColor.withValues(alpha: 0.5),
                                fontSize: 12,
                              ),
                            ),
                          ],
                          const Spacer(),
                          Text(
                            _formatDate(shortcutKey.updatedAt),
                            style: TextStyle(
                              color: themeService.currentTheme.textColor.withValues(alpha: 0.5),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(width: 16),
                
                // Actions
                PopupMenuButton<String>(
                  icon: Icon(
                    Icons.more_vert,
                    color: themeService.currentTheme.textColor.withValues(alpha: 0.5),
                  ),
                  onSelected: (value) {
                    switch (value) {
                      case 'edit':
                        onTap();
                        break;
                      case 'delete':
                        onDelete();
                        break;
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit),
                          SizedBox(width: 8),
                          Text('Edit'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete, color: Colors.red),
                          SizedBox(width: 8),
                          Text('Delete', style: TextStyle(color: Colors.red)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/chat_message.dart';
import '../services/theme_service.dart';

class ChatMessageWidget extends StatelessWidget {
  final ChatMessage message;
  final VoidCallback? onDownload;
  final VoidCallback? onShare;
  final VoidCallback? onCopy;

  const ChatMessageWidget({
    super.key,
    required this.message,
    this.onDownload,
    this.onShare,
    this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    final themeService = Provider.of<ThemeService>(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment:
            message.isFromUser
                ? MainAxisAlignment.end
                : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!message.isFromUser) ...[
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    themeService.currentTheme.accentColor,
                    themeService.currentTheme.accentColor.withValues(
                      alpha: 0.8,
                    ),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: themeService.currentTheme.accentColor.withValues(
                      alpha: 0.3,
                    ),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(Icons.keyboard, size: 16, color: Colors.white),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.75,
              ),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient:
                    message.isFromUser
                        ? LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            themeService.currentTheme.accentColor,
                            themeService.currentTheme.accentColor.withValues(
                              alpha: 0.9,
                            ),
                          ],
                        )
                        : null,
                color:
                    message.isFromUser
                        ? null
                        : themeService.currentTheme.surfaceColor,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(20),
                  topRight: const Radius.circular(20),
                  bottomLeft: Radius.circular(message.isFromUser ? 20 : 4),
                  bottomRight: Radius.circular(message.isFromUser ? 4 : 20),
                ),
                boxShadow: [
                  BoxShadow(
                    color:
                        message.isFromUser
                            ? themeService.currentTheme.accentColor.withValues(
                              alpha: 0.2,
                            )
                            : Colors.black.withValues(alpha: 0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildMessageContent(context, themeService),
                  const SizedBox(height: 8),
                  _buildMessageActions(context, themeService),
                ],
              ),
            ),
          ),
          if (message.isFromUser) ...[
            const SizedBox(width: 8),
            CircleAvatar(
              radius: 16,
              backgroundColor: themeService.currentTheme.primaryColor,
              child: const Icon(Icons.person, size: 16, color: Colors.white),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMessageContent(BuildContext context, ThemeService themeService) {
    switch (message.type) {
      case MessageType.text:
        return Text(
          message.content,
          style: TextStyle(
            color:
                message.isFromUser
                    ? Colors.white
                    : themeService.currentTheme.textColor,
            fontSize: 16,
          ),
        );

      case MessageType.shortcut:
        if (message.shortcutKey != null) {
          return _buildShortcutKeyContent(context, themeService);
        }
        return Text(
          message.content,
          style: TextStyle(
            color:
                message.isFromUser
                    ? Colors.white
                    : themeService.currentTheme.textColor,
            fontSize: 16,
          ),
        );

      case MessageType.image:
        return _buildImageContent(context, themeService);

      case MessageType.file:
        return _buildFileContent(context, themeService);

      case MessageType.system:
        return Text(
          message.content,
          style: TextStyle(
            color: themeService.currentTheme.textColor.withValues(alpha: 0.7),
            fontSize: 14,
            fontStyle: FontStyle.italic,
          ),
        );
    }
  }

  Widget _buildShortcutKeyContent(
    BuildContext context,
    ThemeService themeService,
  ) {
    final shortcutKey = message.shortcutKey!;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.keyboard,
                size: 20,
                color:
                    message.isFromUser
                        ? Colors.white
                        : themeService.currentTheme.accentColor,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  shortcutKey.name,
                  style: TextStyle(
                    color:
                        message.isFromUser
                            ? Colors.white
                            : themeService.currentTheme.textColor,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          if (shortcutKey.description.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              shortcutKey.description,
              style: TextStyle(
                color:
                    message.isFromUser
                        ? Colors.white.withValues(alpha: 0.9)
                        : themeService.currentTheme.textColor.withValues(
                          alpha: 0.8,
                        ),
                fontSize: 14,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          if (shortcutKey.imagePath != null) ...[
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                shortcutKey.imagePath!,
                width: 100,
                height: 100,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 100,
                    height: 100,
                    color: Colors.grey.withValues(alpha: 0.3),
                    child: const Icon(Icons.image_not_supported),
                  );
                },
              ),
            ),
          ],
          if (shortcutKey.filePath != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    _getFileIcon(shortcutKey.fileType ?? ''),
                    size: 20,
                    color:
                        message.isFromUser
                            ? Colors.white
                            : themeService.currentTheme.accentColor,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      shortcutKey.fileName ?? 'File',
                      style: TextStyle(
                        color:
                            message.isFromUser
                                ? Colors.white
                                : themeService.currentTheme.textColor,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildImageContent(BuildContext context, ThemeService themeService) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (message.imagePath != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              message.imagePath!,
              width: 200,
              height: 200,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: 200,
                  height: 200,
                  color: Colors.grey.withValues(alpha: 0.3),
                  child: const Icon(Icons.image_not_supported),
                );
              },
            ),
          ),
        if (message.content.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            message.content,
            style: TextStyle(
              color:
                  message.isFromUser
                      ? Colors.white
                      : themeService.currentTheme.textColor,
              fontSize: 16,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildFileContent(BuildContext context, ThemeService themeService) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Icon(
                _getFileIcon(message.fileType ?? ''),
                size: 24,
                color:
                    message.isFromUser
                        ? Colors.white
                        : themeService.currentTheme.accentColor,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      message.fileName ?? 'File',
                      style: TextStyle(
                        color:
                            message.isFromUser
                                ? Colors.white
                                : themeService.currentTheme.textColor,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (message.fileType != null)
                      Text(
                        message.fileType!.toUpperCase(),
                        style: TextStyle(
                          color:
                              message.isFromUser
                                  ? Colors.white.withValues(alpha: 0.7)
                                  : themeService.currentTheme.textColor
                                      .withValues(alpha: 0.7),
                          fontSize: 12,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (message.content.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            message.content,
            style: TextStyle(
              color:
                  message.isFromUser
                      ? Colors.white
                      : themeService.currentTheme.textColor,
              fontSize: 16,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildMessageActions(BuildContext context, ThemeService themeService) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          _formatTime(message.timestamp),
          style: TextStyle(
            color:
                message.isFromUser
                    ? Colors.white.withValues(alpha: 0.7)
                    : themeService.currentTheme.textColor.withValues(
                      alpha: 0.7,
                    ),
            fontSize: 12,
          ),
        ),
        const SizedBox(width: 8),
        if (message.type == MessageType.shortcut ||
            message.type == MessageType.file ||
            message.type == MessageType.image) ...[
          IconButton(
            icon: Icon(
              Icons.download,
              size: 16,
              color:
                  message.isFromUser
                      ? Colors.white.withValues(alpha: 0.7)
                      : themeService.currentTheme.textColor.withValues(
                        alpha: 0.7,
                      ),
            ),
            onPressed: onDownload,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          const SizedBox(width: 4),
          IconButton(
            icon: Icon(
              Icons.share,
              size: 16,
              color:
                  message.isFromUser
                      ? Colors.white.withValues(alpha: 0.7)
                      : themeService.currentTheme.textColor.withValues(
                        alpha: 0.7,
                      ),
            ),
            onPressed: onShare,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          const SizedBox(width: 4),
          IconButton(
            icon: Icon(
              Icons.copy,
              size: 16,
              color:
                  message.isFromUser
                      ? Colors.white.withValues(alpha: 0.7)
                      : themeService.currentTheme.textColor.withValues(
                        alpha: 0.7,
                      ),
            ),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: message.content));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Copied to clipboard')),
              );
            },
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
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
      case 'xls':
      case 'xlsx':
        return Icons.table_chart;
      case 'ppt':
      case 'pptx':
        return Icons.slideshow;
      case 'zip':
      case 'rar':
        return Icons.archive;
      case 'mp3':
      case 'wav':
        return Icons.audiotrack;
      case 'mp4':
      case 'avi':
        return Icons.videocam;
      case 'jpg':
      case 'jpeg':
      case 'png':
      case 'gif':
        return Icons.image;
      default:
        return Icons.insert_drive_file;
    }
  }

  String _formatTime(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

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

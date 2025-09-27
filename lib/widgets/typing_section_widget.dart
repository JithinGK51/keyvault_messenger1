import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/theme_service.dart';

class TypingSectionWidget extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSend;
  final VoidCallback onClear;

  const TypingSectionWidget({
    super.key,
    required this.controller,
    required this.onSend,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final themeService = Provider.of<ThemeService>(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: themeService.currentTheme.surfaceColor,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            // Clear button
            IconButton(
              icon: Icon(
                Icons.clear_all,
                color: themeService.currentTheme.textColor.withValues(
                  alpha: 0.6,
                ),
              ),
              onPressed: onClear,
              tooltip: 'Clear Screen',
            ),

            // Text input
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: themeService.currentTheme.backgroundColor,
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(
                    color: themeService.currentTheme.textColor.withValues(
                      alpha: 0.1,
                    ),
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
                child: TextField(
                  controller: controller,
                  decoration: InputDecoration(
                    hintText: 'Type a message or shortcut key...',
                    hintStyle: TextStyle(
                      color: themeService.currentTheme.textColor.withValues(
                        alpha: 0.5,
                      ),
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                  style: TextStyle(
                    color: themeService.currentTheme.textColor,
                    fontSize: 16,
                  ),
                  maxLines: null,
                  textCapitalization: TextCapitalization.sentences,
                  onSubmitted: (_) => onSend(),
                ),
              ),
            ),

            const SizedBox(width: 8),

            // Send button
            Container(
              decoration: BoxDecoration(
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
                shape: BoxShape.circle,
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
              child: IconButton(
                icon: const Icon(Icons.send_rounded, color: Colors.white),
                onPressed: controller.text.trim().isNotEmpty ? onSend : null,
                tooltip: 'Send Message',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

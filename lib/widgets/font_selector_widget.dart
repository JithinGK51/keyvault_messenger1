import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/theme_service.dart';
import '../models/app_theme.dart';

class FontSelectorWidget extends StatelessWidget {
  const FontSelectorWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final themeService = Provider.of<ThemeService>(context);
    
    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: BoxDecoration(
        color: themeService.currentTheme.surfaceColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: themeService.currentTheme.textColor.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          
          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Text(
                  'Select Font',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: themeService.currentTheme.textColor,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          
          const Divider(),
          
          // Fonts list
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: AppThemes.availableFonts.length,
              itemBuilder: (context, index) {
                final font = AppThemes.availableFonts[index];
                final isSelected = font == themeService.currentFontFamily;
                
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        themeService.setFontFamily(font);
                        Navigator.pop(context);
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isSelected 
                              ? themeService.currentTheme.accentColor.withValues(alpha: 0.1)
                              : themeService.currentTheme.backgroundColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected 
                                ? themeService.currentTheme.accentColor
                                : themeService.currentTheme.textColor.withValues(alpha: 0.1),
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            // Font icon
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: themeService.currentTheme.accentColor.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Icons.font_download,
                                color: themeService.currentTheme.accentColor,
                                size: 24,
                              ),
                            ),
                            
                            const SizedBox(width: 16),
                            
                            // Font info
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    font,
                                    style: TextStyle(
                                      color: themeService.currentTheme.textColor,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: font,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'The quick brown fox jumps over the lazy dog',
                                    style: TextStyle(
                                      color: themeService.currentTheme.textColor.withValues(alpha: 0.7),
                                      fontSize: 14,
                                      fontFamily: font,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            
                            // Selection indicator
                            if (isSelected)
                              Icon(
                                Icons.check_circle,
                                color: themeService.currentTheme.accentColor,
                                size: 24,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

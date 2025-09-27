import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/theme_service.dart';
import '../models/app_theme.dart';

class ColorSelectorWidget extends StatelessWidget {
  const ColorSelectorWidget({super.key});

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
                  'Select Accent Color',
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

          // Colors grid
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1,
                ),
                itemCount: AppThemes.availableColors.length,
                itemBuilder: (context, index) {
                  final color = AppThemes.availableColors[index];
                  final isSelected =
                      color == themeService.currentTheme.accentColor;

                  return GestureDetector(
                    onTap: () {
                      // Create a custom theme with the selected color
                      themeService.createCustomTheme(
                        name: 'Custom',
                        primaryColor: color,
                        secondaryColor: Colors.grey.withValues(alpha: 0.7),
                        backgroundColor:
                            themeService.currentTheme.backgroundColor,
                        surfaceColor: themeService.currentTheme.surfaceColor,
                        textColor: themeService.currentTheme.textColor,
                        accentColor: color,
                        isDark: themeService.currentTheme.isDark,
                        fontFamily: themeService.currentFontFamily,
                      );
                      Navigator.pop(context);
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected ? Colors.white : Colors.transparent,
                          width: isSelected ? 3 : 0,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withValues(alpha: 0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child:
                          isSelected
                              ? const Icon(
                                Icons.check,
                                color: Colors.white,
                                size: 24,
                              )
                              : null,
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_project_final/controllers/theme_controller.dart';
import 'package:flutter_project_final/utils/app_textstyles.dart';
import 'package:get/get.dart';

class SettingScreen extends StatelessWidget {
  const SettingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Wrap Scaffold in GetBuilder so the whole screen refreshes on toggle
    return GetBuilder<ThemeController>(
      builder: (controller) {
        final isDark = controller.isDarkMode; // Use controller's state

        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          appBar: AppBar(
            leading: IconButton(
              onPressed: () => Get.back(),
              icon: Icon(
                Icons.arrow_back_ios,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
            title: Text(
              'Settings',
              style: AppTextStyles.withColor(
                AppTextStyles.h3,
                isDark ? Colors.white : Colors.black,
              ),
            ),
          ),
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSelection(context, 'Appearance', [
                  _buildThemeToggle(context),
                ]),
                _buildSelection(context, 'Notifications', [
                  _buildSwitchTile(context, 'Push Notifications', 'Receive Push notifications', true),
                  _buildSwitchTile(context, 'Email Notifications', 'Receive email updates', false),
                ]),
                _buildSelection(context, 'Privacy', [
                  // Added 'context' argument here
                  _buildNavigationTile(context, 'Privacy Policy', 'View our privacy policy', Icons.privacy_tip_outlined),
                ]),
                _buildSelection(context, 'Terms', [
                   // Added 'context' argument here
                  _buildNavigationTile(context, 'Terms of Service', 'Read our terms of service', Icons.description_outlined),
                ]),
                _buildSelection(context, 'About', [
                   // Added 'context' argument here
                  _buildNavigationTile(context, 'App Version', '1.0.0', Icons.info_outline),
                ]),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSelection(BuildContext context, String title, List<Widget> children) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
          child: Text(
            title,
            style: AppTextStyles.withColor(
              AppTextStyles.h3,
              isDark ? Colors.grey[400]! : Colors.grey[600]!,
            ),
          ),
        ),
        ...children
      ],
    );
  }

  Widget _buildThemeToggle(BuildContext context) {
    return GetBuilder<ThemeController>(
      builder: (controller) {
        final isDark = controller.isDarkMode;
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: isDark ? Colors.black.withValues(alpha: 0.2) : Colors.grey.withValues(alpha: 0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ListTile(
            leading: Icon(
              isDark ? Icons.dark_mode : Icons.light_mode,
              color: Theme.of(context).primaryColor,
            ),
            title: Text(
              'Dark Mode',
              style: AppTextStyles.withColor(
                AppTextStyles.bodyMedium,
                isDark ? Colors.white : Colors.black,
              ),
            ),
            trailing: Switch.adaptive(
              value: isDark,
              onChanged: (value) => controller.toggleTheme(),
              activeThumbColor: Theme.of(context).primaryColor,
            ),
          ),
        );
      },
    );
  }

  Widget _buildSwitchTile(BuildContext context, String title, String subtitle, bool initialValue) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black.withValues(alpha: 0.2) : Colors.grey.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        title: Text(
          title,
          style: AppTextStyles.withColor(AppTextStyles.bodyMedium, isDark ? Colors.white : Colors.black),
        ),
        subtitle: Text(
          subtitle,
          style: AppTextStyles.withColor(AppTextStyles.bodySmall, isDark ? Colors.grey[400]! : Colors.grey[600]!),
        ),
        trailing: Switch.adaptive(
          value: initialValue,
          onChanged: (bool value) {},
          activeThumbColor: Theme.of(context).primaryColor,
        ),
      ),
    );
  }

  Widget _buildNavigationTile(BuildContext context, String title, String subtitle, IconData icon) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black.withValues(alpha: .2) : Colors.grey.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        leading: Icon(icon, color: Theme.of(context).primaryColor),
        title: Text(
          title,
          style: AppTextStyles.withColor(AppTextStyles.bodyMedium, isDark ? Colors.white : Colors.black),
        ),
        subtitle: Text(
          subtitle,
          style: AppTextStyles.withColor(AppTextStyles.bodySmall, isDark ? Colors.grey[400]! : Colors.grey[600]!),
        ),
        trailing: Icon(
          Icons.chevron_right,
          color: isDark ? Colors.grey[400]! : Colors.grey[600]!,
        ),
        onTap: () {},
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/l10n/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../providers/app_state.dart';
import 'admin_dashboard_screen.dart';
import 'admin_login_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final s = AppStrings.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(s.t('nav_settings'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          _SectionLabel(s.t('settings_preferences')),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.translate_rounded,
                      color: AppTheme.primary),
                  title: Text(s.t('settings_language')),
                  trailing: DropdownButton<String>(
                    value: state.localeCode,
                    underline: const SizedBox.shrink(),
                    items: const [
                      DropdownMenuItem(value: 'en', child: Text('English')),
                      DropdownMenuItem(value: 'fr', child: Text('Français')),
                      DropdownMenuItem(value: 'ar', child: Text('العربية')),
                    ],
                    onChanged: (value) {
                      if (value != null) state.setLocaleCode(value);
                    },
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.straighten_rounded,
                      color: AppTheme.accent),
                  title: Text(s.t('settings_units')),
                  trailing: SegmentedButton<bool>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(value: true, label: Text(s.t('metric'))),
                      ButtonSegment(value: false, label: Text(s.t('us'))),
                    ],
                    selected: {state.useMetric},
                    onSelectionChanged: (sel) => state.setUseMetric(sel.first),
                  ),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.eco_outlined, color: Colors.green),
                  title: Text(s.t('settings_veg_mode')),
                  subtitle: Text(s.t('settings_veg_mode_desc')),
                  value: state.vegetarianMode,
                  onChanged: state.setVegetarianMode,
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.dark_mode_outlined),
                  title: Text(s.t('settings_dark_mode')),
                  value: state.darkMode,
                  onChanged: state.setDarkMode,
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          _SectionLabel(s.t('settings_backend')),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(
                    state.isFirebaseOnline
                        ? Icons.cloud_done_rounded
                        : Icons.cloud_off_rounded,
                    color: state.isFirebaseOnline
                        ? AppTheme.accent
                        : Colors.amber.shade700,
                  ),
                  title: Text(
                    state.isFirebaseOnline
                        ? s.t('status_online')
                        : s.t('status_demo'),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.admin_panel_settings_rounded,
                    color: AppTheme.primary,
                  ),
                  title: Text(s.t('admin_panel')),
                  subtitle: Text(s.t('admin_panel_desc')),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    if (state.isAdmin) {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const AdminDashboardScreen(),
                        ),
                      );
                    } else {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const AdminLoginScreen(),
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;

  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.6,
          color: Theme.of(context)
              .colorScheme
              .onSurface
              .withValues(alpha: 0.55),
        ),
      ),
    );
  }
}

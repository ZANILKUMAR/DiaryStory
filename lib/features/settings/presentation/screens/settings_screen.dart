import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:diary_story/features/theme/presentation/providers/theme_provider.dart';
import 'package:diary_story/config/theme.dart';
import 'package:diary_story/features/auth/presentation/providers/auth_provider.dart';
import 'package:diary_story/core/services/biometric_service.dart';

/// Settings screen
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late bool _isBiometricEnabled;
  late bool _isPinSet;

  @override
  void initState() {
    super.initState();
    _isBiometricEnabled = false; // Default value
    _isPinSet = false; // Default value
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      final enabled = await BiometricService.getBiometricPreference();
      if (mounted) {
        setState(() {
          _isBiometricEnabled = enabled;
        });
      }
    } catch (e) {
      // Silently fail on web
    }

    try {
      final pinSet = await ref.read(pinSetupProvider.future);
      if (mounted) {
        setState(() {
          _isPinSet = pinSet;
        });
      }
    } catch (e) {
      // Default to false on error
      if (mounted) {
        setState(() {
          _isPinSet = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentTheme = ref.watch(themeTypeProvider);
    final fontFamily = ref.watch(fontFamilyProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        elevation: 0,
      ),
      body: ListView(
        children: [
          // Security Settings
          _buildSectionHeader(context, 'Security'),
          _buildListTile(
            context,
            icon: Icons.fingerprint,
            title: 'Biometric Authentication',
            subtitle: 'Use fingerprint or face to unlock',
            trailing: Switch(
              value: _isBiometricEnabled,
              onChanged: (value) {
                setState(() {
                  _isBiometricEnabled = value;
                });
                if (value) {
                  ref.read(authProvider.notifier).enableBiometric();
                } else {
                  ref.read(authProvider.notifier).disableBiometric();
                }
              },
            ),
          ),
          _buildListTile(
            context,
            icon: Icons.lock,
            title: _isPinSet ? 'Change PIN' : 'Set PIN',
            subtitle: _isPinSet ? 'Update your 4-digit PIN' : 'Create a 4-digit PIN for security',
            onTap: () {
              if (_isPinSet) {
                _showChangePinDialog(context);
              } else {
                _showSetupPinDialog(context);
              }
            },
          ),
          _buildListTile(
            context,
            icon: Icons.timer_off,
            title: 'Auto-lock Timer',
            subtitle: '5 minutes of inactivity',
            onTap: () {
              _showAutoLockDialog(context);
            },
          ),
          const Divider(),

          // Appearance Settings
          _buildSectionHeader(context, 'Appearance'),
          _buildListTile(
            context,
            icon: Icons.palette,
            title: 'Theme',
            subtitle: currentTheme.displayName,
            onTap: () {
              _showThemeSelector(context);
            },
          ),
          _buildListTile(
            context,
            icon: Icons.text_fields,
            title: 'Font',
            subtitle: fontFamily,
            onTap: () {
              _showFontSelector(context);
            },
          ),
          const Divider(),

          // Backup & Restore
          _buildSectionHeader(context, 'Backup & Restore'),
          _buildListTile(
            context,
            icon: Icons.cloud_upload,
            title: 'Backup & Restore',
            subtitle: 'Backup, restore, or export diary entries',
            onTap: () {
              Navigator.of(context).pushNamed('/backup-restore');
            },
          ),
          const Divider(),

          // About
          _buildSectionHeader(context, 'About'),
          _buildListTile(
            context,
            icon: Icons.info,
            title: 'Version',
            subtitle: '1.0.0',
            onTap: null,
          ),
          _buildListTile(
            context,
            icon: Icons.description,
            title: 'Privacy Policy',
            subtitle: 'Read our privacy policy',
            onTap: () {
              // Open privacy policy
            },
          ),
          _buildListTile(
            context,
            icon: Icons.description,
            title: 'Terms of Service',
            subtitle: 'Read our terms',
            onTap: () {
              // Open terms
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
            ),
      ),
    );
  }

  Widget _buildListTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
    Widget? trailing,
  }) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: trailing,
      onTap: onTap,
    );
  }

  void _showSetupPinDialog(BuildContext context) {
    final newPinController = TextEditingController();
    final confirmPinController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Set PIN'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Create a 4-digit PIN for your diary'),
            const SizedBox(height: 16),
            TextField(
              controller: newPinController,
              decoration: const InputDecoration(labelText: 'New PIN'),
              obscureText: true,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: confirmPinController,
              decoration: const InputDecoration(labelText: 'Confirm PIN'),
              obscureText: true,
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (newPinController.text.length != 4) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('PIN must be 4 digits')),
                );
                return;
              }
              if (newPinController.text != confirmPinController.text) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('PINs do not match')),
                );
                return;
              }

              ref.read(authProvider.notifier).setupPin(newPinController.text).then((success) {
                if (success) {
                  setState(() {
                    _isPinSet = true;
                  });
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('PIN set successfully')),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Failed to set PIN')),
                  );
                }
              });
            },
            child: const Text('Set'),
          ),
        ],
      ),
    );
  }

  void _showChangePinDialog(BuildContext context) {
    final oldPinController = TextEditingController();
    final newPinController = TextEditingController();
    final confirmPinController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Change PIN'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: oldPinController,
              decoration: const InputDecoration(labelText: 'Current PIN'),
              obscureText: true,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: newPinController,
              decoration: const InputDecoration(labelText: 'New PIN'),
              obscureText: true,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: confirmPinController,
              decoration: const InputDecoration(labelText: 'Confirm PIN'),
              obscureText: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (newPinController.text != confirmPinController.text) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('PINs do not match')),
                );
                return;
              }

              ref.read(authProvider.notifier).changePin(
                oldPinController.text,
                newPinController.text,
              ).then((success) {
                if (success) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('PIN changed successfully')),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Failed to change PIN')),
                  );
                }
              });
            },
            child: const Text('Change'),
          ),
        ],
      ),
    );
  }

  void _showAutoLockDialog(BuildContext context) {
    final durations = [
      Duration(minutes: 1),
      Duration(minutes: 5),
      Duration(minutes: 15),
      Duration(minutes: 30),
    ];

    showDialog(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Auto-lock Timer'),
        children: durations.map((duration) {
          return SimpleDialogOption(
            onPressed: () {
              ref.read(autoLockTimerProvider.notifier).state = duration;
              Navigator.pop(context);
            },
            child: Text('${duration.inMinutes} minutes'),
          );
        }).toList(),
      ),
    );
  }

  void _showThemeSelector(BuildContext context) {
    final currentTheme = ref.watch(themeTypeProvider);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Theme'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            shrinkWrap: true,
            children: ThemeType.values.map<Widget>((themeType) {
              final theme = themeType.theme;
              final isSelected = currentTheme == themeType;
              final seedColor = theme.lightTheme.colorScheme.primary;
              
              return Card(
                color: isSelected ? seedColor.withAlpha(25) : null,
                shape: isSelected 
                    ? RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: seedColor, width: 2),
                      )
                    : null,
                child: ListTile(
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: seedColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  title: Text(themeType.displayName),
                  trailing: isSelected ? const Icon(Icons.check, color: Colors.green) : null,
                  onTap: () {
                    ref.read(themeTypeProvider.notifier).state = themeType;
                    saveThemePreference(ref, themeType);
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('${themeType.displayName} theme applied')),
                    );
                  },
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  void _showFontSelector(BuildContext context) {
    final fonts = ['Poppins', 'Merriweather', 'Roboto'];
    final currentFont = ref.watch(fontFamilyProvider);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Font'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: fonts.map((font) {
            final isSelected = currentFont == font;
            return ListTile(
              title: Text(font, style: TextStyle(fontFamily: font)),
              trailing: isSelected ? const Icon(Icons.check, color: Colors.green) : null,
              onTap: () {
                ref.read(fontFamilyProvider.notifier).state = font;
                saveFontPreference(ref, font);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('$font font applied')),
                );
              },
            );
          }).toList(),
        ),
      ),
    );
  }
}

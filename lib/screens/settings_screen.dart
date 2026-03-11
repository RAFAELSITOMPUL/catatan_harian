import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import '../providers/app_provider.dart';
import '../providers/auth_provider.dart';
import '../database/backup_helper.dart';
import '../services/notification_service.dart';
import 'splash_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _showColorPicker(BuildContext context, AppProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Pilih Warna Tema'),
        content: SingleChildScrollView(
          child: BlockPicker(
            pickerColor: provider.themeColor,
            onColorChanged: (color) {
              provider.setThemeColor(color);
              Navigator.pop(context);
            },
          ),
        ),
      ),
    );
  }

  void _showTimePicker(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 20, minute: 0),
    );
    if (picked != null) {
      await NotificationService.scheduleDailyReminder(picked.hour, picked.minute);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Pengingat diatur pada ${picked.format(context)}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(appProvider.translate('settings')),
      ),
      body: ListView(
        children: [
          const SizedBox(height: 20),
          Center(
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Theme.of(context).brightness == Brightness.dark 
                        ? Colors.grey[800] 
                        : Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 10,
                        spreadRadius: 2,
                      )
                    ],
                  ),
                  child: Image.asset(
                    'assets/logo.png',
                    width: 80,
                    height: 80,
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  appProvider.translate('app_title'),
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                Text(
                  'Versi 1.1.0',
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
          
          // Bagian Keamanan
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text('Keamanan & Privasi', style: TextStyle(color: Colors.teal, fontWeight: FontWeight.bold)),
          ),
          ListTile(
            leading: const Icon(Icons.fingerprint, color: Colors.teal),
            title: const Text('Kunci Biometrik'),
            subtitle: const Text('Gunakan Sidik Jari/Wajah untuk membuka aplikasi'),
            trailing: Switch(
              value: authProvider.isBiometricEnabled,
              onChanged: (val) async {
                if (val) {
                  // Jika ingin mengaktifkan, minta auth dulu biar aman
                  bool success = await authProvider.auth.authenticate(
                    localizedReason: 'Konfirmasi biometrik untuk mengaktifkan kunci',
                  );
                  if (success) {
                    authProvider.setBiometricEnabled(true);
                  }
                } else {
                  authProvider.setBiometricEnabled(false);
                }
              },
            ),
          ),
          
          // Bagian Backup & Restore
          const Divider(),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text('Data & Penyimpanan', style: TextStyle(color: Colors.teal, fontWeight: FontWeight.bold)),
          ),
          ListTile(
            leading: const Icon(Icons.cloud_upload_outlined, color: Colors.blue),
            title: const Text('Ekspor Data (Backup)'),
            subtitle: const Text('Simpan semua catatan ke file .json'),
            onTap: () async {
              String? path = await BackupHelper.exportToJSON();
              if (path != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Backup berhasil disimpan di: $path')),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Gagal melakukan backup.')),
                );
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.cloud_download_outlined, color: Colors.green),
            title: const Text('Impor Data (Restore)'),
            subtitle: const Text('Pulihkan catatan dari file backup'),
            onTap: () async {
              bool success = await BackupHelper.importFromJSON();
              if (success) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Data berhasil dipulihkan!')),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Gagal memulihkan data.')),
                );
              }
            },
          ),

          // Bagian Tampilan (BARU)
          const Divider(),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text('Tampilan & Estetika', style: TextStyle(color: Colors.teal, fontWeight: FontWeight.bold)),
          ),
          ListTile(
            leading: Icon(Icons.palette_outlined, color: appProvider.themeColor),
            title: const Text('Warna Tema'),
            subtitle: const Text('Kustomisasi warna dasar aplikasi'),
            onTap: () => _showColorPicker(context, appProvider),
          ),
          ListTile(
            leading: const Icon(Icons.notifications_active_outlined, color: Colors.orange),
            title: const Text('Pengingat Menulis'),
            subtitle: const Text('Setel jam untuk diingatkan menulis diary'),
            onTap: () => _showTimePicker(context),
          ),

          const Divider(),
          // Pengaturan Tema
          ListTile(
            leading: const Icon(Icons.color_lens_outlined, color: Colors.teal),
            title: Text(appProvider.translate('theme')),
            subtitle: Text(appProvider.themeMode == ThemeMode.system
                ? appProvider.translate('system_theme')
                : appProvider.themeMode == ThemeMode.dark
                    ? appProvider.translate('dark_theme')
                    : appProvider.translate('light_theme')),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text(appProvider.translate('select_theme')),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      RadioListTile<ThemeMode>(
                        title: Text(appProvider.translate('system_theme')),
                        value: ThemeMode.system,
                        groupValue: appProvider.themeMode,
                        onChanged: (val) {
                          appProvider.setThemeMode(val!);
                          Navigator.pop(context);
                        },
                      ),
                      RadioListTile<ThemeMode>(
                        title: Text(appProvider.translate('light_theme')),
                        value: ThemeMode.light,
                        groupValue: appProvider.themeMode,
                        onChanged: (val) {
                          appProvider.setThemeMode(val!);
                          Navigator.pop(context);
                        },
                      ),
                      RadioListTile<ThemeMode>(
                        title: Text(appProvider.translate('dark_theme')),
                        value: ThemeMode.dark,
                        groupValue: appProvider.themeMode,
                        onChanged: (val) {
                          appProvider.setThemeMode(val!);
                          Navigator.pop(context);
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          // Pengaturan Bahasa
          ListTile(
            leading: const Icon(Icons.language, color: Colors.teal),
            title: Text(appProvider.translate('language')),
            subtitle: Text(appProvider.language),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text(appProvider.translate('select_lang')),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      'Bahasa Indonesia',
                      'English',
                      'Basa Sunda',
                      'Boso Jowo',
                      'Mandarin',
                      'Japanese'
                    ].map((lang) => RadioListTile<String>(
                      title: Text(lang),
                      value: lang,
                      groupValue: appProvider.language,
                      onChanged: (val) {
                        appProvider.setLanguage(val!);
                        Navigator.pop(context);
                      },
                    )).toList(),
                  ),
                ),
              );
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.refresh_rounded, color: Colors.teal),
            title: Text(appProvider.translate('see_splash')),
            subtitle: Text(appProvider.translate('back_to_splash')),
            onTap: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const SplashScreen()),
                (route) => false,
              );
            },
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              appProvider.translate('help_support'),
              style: const TextStyle(color: Colors.teal, fontWeight: FontWeight.bold),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.help_outline, color: Colors.grey),
            title: Text(appProvider.translate('help_center')),
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text(appProvider.translate('help_center')),
                  content: const Text('Silakan hubungi kami di support@catatanharian.id untuk bantuan lebih lanjut.'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Tutup'),
                    ),
                  ],
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined, color: Colors.grey),
            title: Text(appProvider.translate('privacy_policy')),
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text(appProvider.translate('privacy_policy')),
                  content: const SingleChildScrollView(
                    child: Text(
                      'Kebijakan Privasi\n\n'
                      'Aplikasi Catatan Harian menjaga privasi data Anda. Semua catatan disimpan secara lokal di perangkat Anda menggunakan database SQLite dan tidak dikirim ke server mana pun.\n\n'
                      'Kami tidak mengumpulkan informasi pribadi Anda.',
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Tutup'),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 20),
          Center(
            child: Text(
              appProvider.translate('made_with'),
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

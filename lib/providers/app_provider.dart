import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class AppProvider with ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;
  String _language = 'Bahasa Indonesia';
  Color _themeColor = Colors.teal;
  Map<String, String> _apiHolidays = {};
  Map<String, dynamic>? _todayHoliday;

  ThemeMode get themeMode => _themeMode;
  String get language => _language;
  Color get themeColor => _themeColor;
  Map<String, String> get apiHolidays => _apiHolidays;
  Map<String, dynamic>? get todayHoliday => _todayHoliday;

  AppProvider() {
    fetchHolidays();
    fetchTodayHoliday();
  }

  Future<void> fetchTodayHoliday() async {
    try {
      final response = await http.get(Uri.parse('https://libur.deno.dev/api/today'));
      if (response.statusCode == 200) {
        _todayHoliday = json.decode(response.body);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error fetching today holiday: $e');
    }
  }

  Future<void> fetchHolidays() async {
    try {
      final response = await http.get(Uri.parse('https://libur.deno.dev/api'));
      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        Map<String, String> newHolidays = {};
        for (var item in data) {
          // Format dari API: yyyy-MM-dd
          String date = item['date']; 
          String name = item['name'] ?? 'Hari Libur';
          newHolidays[date] = name;
        }
        _apiHolidays = newHolidays;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error fetching holidays: $e');
    }
  }

  final Map<String, Map<String, String>> _translations = {
    'Bahasa Indonesia': {
      'app_title': 'Catatan Harian',
      'search_hint': 'Cari catatan...',
      'settings': 'Pengaturan',
      'about_app': 'Tentang Aplikasi',
      'about_desc': 'Aplikasi catatan ringan dengan SQLite',
      'theme': 'Tema Aplikasi',
      'language': 'Bahasa',
      'see_splash': 'Lihat Splash Screen',
      'back_to_splash': 'Kembali ke layar pembuka',
      'help_support': 'Bantuan & Dukungan',
      'help_center': 'Pusat Bantuan',
      'privacy_policy': 'Kebijakan Privasi',
      'made_with': 'Dibuat dengan ❤️ untukmu',
      'no_notes': 'Belum ada jejak tulisanmu.',
      'deleted': 'Catatan dihapus',
      'online_banner': 'Terhubung kembali dengan semesta!',
      'offline_banner': 'Koneksi terputus. Yuk, hubungkan ke WiFi rumah!',
      'offline_hint': 'Menenun kembali koneksi... sembari itu, silakan baca catatan lamamu.',
      'select_theme': 'Pilih Tema',
      'system_theme': 'Ikuti Sistem',
      'light_theme': 'Mode Terang',
      'dark_theme': 'Mode Gelap',
      'select_lang': 'Pilih Bahasa',
      'saved': 'Tersimpan',
    },
    'English': {
      'app_title': 'Daily Notes',
      'search_hint': 'Search notes...',
      'settings': 'Settings',
      'about_app': 'About App',
      'about_desc': 'Lightweight notes app with SQLite',
      'theme': 'App Theme',
      'language': 'Language',
      'see_splash': 'View Splash Screen',
      'back_to_splash': 'Back to opening screen',
      'help_support': 'Help & Support',
      'help_center': 'Help Center',
      'privacy_policy': 'Privacy Policy',
      'made_with': 'Made with ❤️ for you',
      'no_notes': 'No traces of your writing yet.',
      'deleted': 'Note deleted',
      'online_banner': 'Reconnected with the universe!',
      'offline_banner': 'Connection lost. Let\'s connect to home WiFi!',
      'offline_hint': 'Weaving connection back... meanwhile, read your old notes.',
      'select_theme': 'Select Theme',
      'system_theme': 'Follow System',
      'light_theme': 'Light Mode',
      'dark_theme': 'Dark Mode',
      'select_lang': 'Select Language',
      'saved': 'Saved',
    },
    'Japanese': {
      'app_title': '日記帳',
      'search_hint': 'メモを検索...',
      'settings': '設定',
      'about_app': 'アプリについて',
      'about_desc': 'SQLiteを使用した軽量なメモアプリ',
      'theme': 'アプリのテーマ',
      'language': '言語',
      'see_splash': 'スプラッシュ画面を表示',
      'back_to_splash': 'オープニング画面に戻る',
      'help_support': 'ヘルプとサポート',
      'help_center': 'ヘルプセンター',
      'privacy_policy': 'プライバシーポリシー',
      'made_with': 'あなたのための❤️で作られました',
      'no_notes': 'まだノートがありません。',
      'deleted': 'ノートを削除しました',
      'online_banner': '宇宙と再接続しました！',
      'offline_banner': '接続が切れました。家のWiFiに接続しましょう！',
      'offline_hint': '接続を再構築中... その間、古いノートを読んでください。',
      'select_theme': 'テーマを選択',
      'system_theme': 'システムに従う',
      'light_theme': 'ライトモード',
      'dark_theme': 'ダークモード',
      'select_lang': '言語を選択',
      'saved': '保存しました',
    },
    'Mandarin': {
      'app_title': '日记本',
      'search_hint': '搜索笔记...',
      'settings': '设置',
      'about_app': '关于应用',
      'about_desc': '使用 SQLite 的轻量级笔记应用',
      'theme': '应用主题',
      'language': '语言',
      'see_splash': '查看启动画面',
      'back_to_splash': '返回启动页',
      'help_support': '帮助与支持',
      'help_center': '帮助中心',
      'privacy_policy': '隐私政策',
      'made_with': '用心 ❤️ 为您制作',
      'no_notes': '还没有笔记。',
      'deleted': '笔记已删除',
      'online_banner': '重新连接！',
      'offline_banner': '连接断开。请连接 WiFi！',
      'offline_hint': '正在重新连接... 同时，阅读您的旧笔记。',
      'select_theme': '选择主题',
      'system_theme': '跟随系统',
      'light_theme': '浅色模式',
      'dark_theme': '深色模式',
      'select_lang': '选择语言',
      'saved': '已保存',
    },
    'Boso Jowo': {
      'app_title': 'Cathetan Padinan',
      'search_hint': 'Goleki cathetan...',
      'settings': 'Setelan',
      'about_app': 'Babagan Aplikasi',
      'about_desc': 'Aplikasi cathetan entheng nganggo SQLite',
      'theme': 'Tema Aplikasi',
      'language': 'Basa',
      'see_splash': 'Deleng Splash Screen',
      'back_to_splash': 'Bali menyang layar pambuka',
      'help_support': 'Pitulung & Dhukungan',
      'help_center': 'Pusat Pitulung',
      'privacy_policy': 'Kabijakan Privasi',
      'made_with': 'Digawe kanthi ❤️ kanggo sampeyan',
      'no_notes': 'Durung ana cathetan.',
      'deleted': 'Cathetan dibusak',
      'online_banner': 'Nyambung maneh karo jagad raya!',
      'offline_banner': 'Sambungan pedhot. Ayo, sambungake menyang WiFi omah!',
      'offline_hint': 'Nenun maneh sambungan... sauntara kuwi, waca cathetan lawasmu.',
      'select_theme': 'Pilih Tema',
      'system_theme': 'Melu Sistem',
      'light_theme': 'Mode Padhang',
      'dark_theme': 'Mode Peteng',
      'select_lang': 'Pilih Basa',
      'saved': 'Wis disimpen',
    },
    'Basa Sunda': {
      'app_title': 'Catatan Poéan',
      'search_hint': 'Téangan catatan...',
      'settings': 'Setélan',
      'about_app': 'Ngeunaan Aplikasi',
      'about_desc': 'Aplikasi catatan hampang nganggo SQLite',
      'theme': 'Téma Aplikasi',
      'language': 'Basa',
      'see_splash': 'Tingali Splash Screen',
      'back_to_splash': 'Balik deui ka layar bubuka',
      'help_support': 'Bantuan & Rojongan',
      'help_center': 'Pusat Bantuan',
      'privacy_policy': 'Kawijakan Privasi',
      'made_with': 'Dijieun kalayan ❤️ pikeun anjeun',
      'no_notes': 'Teu aya tapak tulisan anjeun.',
      'deleted': 'Catatan dihapus',
      'online_banner': 'Nyambung deui sareng jagat raya!',
      'offline_banner': 'Sambungan pegat. Hayu, sambungkeun ka WiFi imah!',
      'offline_hint': 'Nenun deui sambungan... bari nungguan, mangga baca catatan lami anjeun.',
      'select_theme': 'Pilih Téma',
      'system_theme': 'Tuturkeun Sistem',
      'light_theme': 'Modeu Caang',
      'dark_theme': 'Modeu Poék',
      'select_lang': 'Pilih Basa',
      'saved': 'Tos disimpen',
    },
  };

  String translate(String key) {
    return _translations[_language]?[key] ?? _translations['Bahasa Indonesia']![key] ?? key;
  }

  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    notifyListeners();
  }

  void setThemeColor(Color color) {
    _themeColor = color;
    notifyListeners();
  }

  void setLanguage(String lang) {
    _language = lang;
    notifyListeners();
  }
}

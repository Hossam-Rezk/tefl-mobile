import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:tefl/core/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

/// Only the public anon key ships in the app. Override per environment with
/// --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
const supabaseUrl = String.fromEnvironment('SUPABASE_URL',
    defaultValue: 'https://nlbmjwpkzedphjkhtkmo.supabase.co');
const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY',
    defaultValue:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im5sYm1qd3BremVkcGhqa2h0a21vIiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTQxODAyMTQsImV4cCI6MjEwOTc1NjIxNH0.9GtkEGD73cOTEFRkr49FYDgZ91rW1QZJIvXKS2lulJY');

SupabaseClient get db => Supabase.instance.client;
String? get currentUserId => db.auth.currentUser?.id;

/// Keeps the Supabase session in the Android keystore / iOS keychain.
class SecureSessionStorage extends LocalStorage {
  static const _key = 'tefl_session';
  final _storage = const FlutterSecureStorage();

  @override
  Future<void> initialize() async {}
  @override
  Future<bool> hasAccessToken() => _storage.containsKey(key: _key);
  @override
  Future<String?> accessToken() => _storage.read(key: _key);
  @override
  Future<void> removePersistedSession() => _storage.delete(key: _key);
  @override
  Future<void> persistSession(String persistSessionString) =>
      _storage.write(key: _key, value: persistSessionString);
}

/// Offline cache of JSON payloads, plus small device settings.
class AppCache {
  static const _boxName = 'tefl_cache';
  static Box get _box => Hive.box(_boxName);

  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(_boxName);
  }

  static Future<void> putJson(String key, Object? value) =>
      _box.put(key, jsonEncode(value));

  static dynamic getJson(String key) {
    final raw = _box.get(key);
    return raw == null ? null : jsonDecode(raw as String);
  }

  static String? getString(String key) => _box.get(key) as String?;
  static Future<void> putString(String key, String value) =>
      _box.put(key, value);
  static Future<void> remove(String key) => _box.delete(key);
}

/// Retries transient failures with a short backoff.
Future<T> withRetry<T>(Future<T> Function() action, {int attempts = 3}) async {
  for (var i = 1;; i++) {
    try {
      return await action();
    } on PostgrestException {
      rethrow;
    } catch (_) {
      if (i >= attempts) rethrow;
      await Future<void>.delayed(Duration(milliseconds: 400 * i));
    }
  }
}

// ---------- App state ----------

class LocaleNotifier extends StateNotifier<Locale> {
  LocaleNotifier() : super(Locale(AppCache.getString('language') ?? 'ar'));

  Future<void> set(String code) async {
    state = Locale(code);
    await AppCache.putString('language', code);
    final uid = currentUserId;
    if (uid != null) {
      await db.from('profiles').update({'language': code}).eq('id', uid);
    }
  }
}

final localeProvider =
    StateNotifierProvider<LocaleNotifier, Locale>((_) => LocaleNotifier());

/// True when browsing without an account.
final guestProvider = StateProvider<bool>((_) => false);

final authStateProvider =
    StreamProvider<AuthState>((_) => db.auth.onAuthStateChange);

// ---------- Helpers ----------

extension L10nX on BuildContext {
  AppLocalizations get l => AppLocalizations.of(this)!;
  bool get isAr => Localizations.localeOf(this).languageCode == 'ar';

  /// Reads a bilingual column pair such as name_ar / name_en.
  String pick(Map row, String base) {
    final primary = row['${base}_${isAr ? 'ar' : 'en'}'];
    final fallback = row['${base}_${isAr ? 'en' : 'ar'}'];
    return (primary ?? fallback ?? '').toString();
  }

  String formatDate(String? iso) {
    if (iso == null) return '';
    final d = DateTime.tryParse(iso)?.toLocal();
    if (d == null) return '';
    return DateFormat.yMMMd(isAr ? 'ar' : 'en').format(d);
  }

  String money(num value, [String currency = 'EGP']) {
    return '${number(value)} ${currencyLabel(currency)}';
  }

  String number(num value) => NumberFormat.decimalPattern(isAr ? 'ar' : 'en').format(value);

  String currencyLabel(String currency) {
    final code = currency.trim();
    if (!isAr) return code;
    return switch (code) {
      'EGP' => 'ج.م',
      'USD' => 'دولار',
      'GBP' => 'جنيه إسترليني',
      _ => code,
    };
  }

  void toast(String message) => ScaffoldMessenger.of(this)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// Pregnancy week is converted once to a due date; only dates are stored.
DateTime dueDateFromWeek(int week, DateTime today) =>
    DateTime(today.year, today.month, today.day + (40 - week) * 7);

/// The "Has your baby arrived?" prompt starts 14 days after the due date.
bool shouldAskIfBorn(DateTime dueDate, DateTime today) {
  final day = DateTime(today.year, today.month, today.day);
  return !day.isBefore(dueDate.add(const Duration(days: 14)));
}

String isoDate(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

Future<void> openExternal(BuildContext context, Uri uri) async {
  final failure = context.l.genericError;
  final messenger = ScaffoldMessenger.of(context);
  final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (!ok) messenger.showSnackBar(SnackBar(content: Text(failure)));
}

ThemeData buildTheme() {
  const seed = Color(0xFF2F6FED);
  final scheme = ColorScheme.fromSeed(seedColor: seed);
  return ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    fontFamily: GoogleFonts.cairo().fontFamily,
    scaffoldBackgroundColor: const Color(0xFFF7F8FC),
    appBarTheme: const AppBarTheme(
        centerTitle: false, scrolledUnderElevation: 0, backgroundColor: Color(0xFFF7F8FC)),
    cardTheme: CardThemeData(
      elevation: 0,
      color: Colors.white,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: .5)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
  );
}

import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

const _store = FlutterSecureStorage();
const _profileKey = 'stoxs_profile_v1';

class UserProfile {
  const UserProfile({
    this.name = 'Investor',
    this.email = '',
    this.phone = '',
    this.investorType = 'Long-term',
    this.defaultWeekly = true,
    this.defaultCandle = true,
    this.alertsEnabled = true,
    this.language = 'English',
  });

  final String name;
  final String email;
  final String phone;
  final String investorType;
  final bool defaultWeekly;
  final bool defaultCandle;
  final bool alertsEnabled;
  final String language;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'ST';
    if (parts.length == 1) return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  UserProfile copyWith({
    String? name,
    String? email,
    String? phone,
    String? investorType,
    bool? defaultWeekly,
    bool? defaultCandle,
    bool? alertsEnabled,
    String? language,
  }) =>
      UserProfile(
        name: name ?? this.name,
        email: email ?? this.email,
        phone: phone ?? this.phone,
        investorType: investorType ?? this.investorType,
        defaultWeekly: defaultWeekly ?? this.defaultWeekly,
        defaultCandle: defaultCandle ?? this.defaultCandle,
        alertsEnabled: alertsEnabled ?? this.alertsEnabled,
        language: language ?? this.language,
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
        'phone': phone,
        'investorType': investorType,
        'defaultWeekly': defaultWeekly,
        'defaultCandle': defaultCandle,
        'alertsEnabled': alertsEnabled,
        'language': language,
      };

  factory UserProfile.fromJson(Map<String, dynamic> j) => UserProfile(
        name: (j['name'] as String?) ?? 'Investor',
        email: (j['email'] as String?) ?? '',
        phone: (j['phone'] as String?) ?? '',
        investorType: (j['investorType'] as String?) ?? 'Long-term',
        defaultWeekly: (j['defaultWeekly'] as bool?) ?? true,
        defaultCandle: (j['defaultCandle'] as bool?) ?? true,
        alertsEnabled: (j['alertsEnabled'] as bool?) ?? true,
        language: (j['language'] as String?) ?? 'English',
      );
}

Future<UserProfile> readProfile() async {
  try {
    final raw = await _store.read(key: _profileKey);
    if (raw == null || raw.isEmpty) return const UserProfile();
    return UserProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  } catch (_) {
    return const UserProfile();
  }
}

Future<void> saveProfile(UserProfile profile) => _store.write(
      key: _profileKey,
      value: jsonEncode(profile.toJson()),
    );

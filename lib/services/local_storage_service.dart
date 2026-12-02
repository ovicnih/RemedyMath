import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_constants.dart';
import '../models/models.dart';

/// Penyimpanan lokal di perangkat (offline).
class LocalStorageService {
  static const String _keyHistory = 'remedimath.theta_history';
  SharedPreferences? _prefs;

  Future<void> init() async => _prefs = await SharedPreferences.getInstance();

  SharedPreferences get _p => _prefs!;

  UserProfile? loadProfile() {
    final String? s = _p.getString(AppConstants.keyProfile);
    if (s == null) return null;
    try {
      return UserProfile.fromJson(jsonDecode(s) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveProfile(UserProfile p) =>
      _p.setString(AppConstants.keyProfile, jsonEncode(p.toJson()));

  DiagnosticResult? loadLatestResult() {
    final String? s = _p.getString(AppConstants.keyLatestResult);
    if (s == null) return null;
    try {
      return DiagnosticResult.fromJson(jsonDecode(s) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveLatestResult(DiagnosticResult r) =>
      _p.setString(AppConstants.keyLatestResult, jsonEncode(r.toJson()));

  List<RemedialSession> loadSessions() {
    final List<RemedialSession> out = <RemedialSession>[];
    for (final Map<String, dynamic> item in _list(AppConstants.keySessions)) {
      try {
        out.add(RemedialSession.fromJson(item));
      } catch (_) {}
    }
    return out;
  }

  Future<void> saveSessions(List<RemedialSession> l) => _p.setString(
      AppConstants.keySessions, jsonEncode(l.map((e) => e.toJson()).toList()));

  List<ThetaPoint> loadHistory() {
    final List<ThetaPoint> out = <ThetaPoint>[];
    for (final Map<String, dynamic> item in _list(_keyHistory)) {
      try {
        out.add(ThetaPoint.fromJson(item));
      } catch (_) {}
    }
    return out;
  }

  Future<void> saveHistory(List<ThetaPoint> l) =>
      _p.setString(_keyHistory, jsonEncode(l.map((e) => e.toJson()).toList()));

  Set<String> loadStudied() =>
      (_p.getStringList(AppConstants.keyStudiedNodes) ?? <String>[]).toSet();

  Future<void> saveStudied(Set<String> s) =>
      _p.setStringList(AppConstants.keyStudiedNodes, s.toList());

  Future<void> clearAll() async {
    for (final String k in <String>[
      AppConstants.keyProfile,
      AppConstants.keyLatestResult,
      AppConstants.keySessions,
      AppConstants.keyStudiedNodes,
      _keyHistory,
    ]) {
      await _p.remove(k);
    }
  }

  List<Map<String, dynamic>> _list(String key) {
    final String? s = _p.getString(key);
    if (s == null) return <Map<String, dynamic>>[];
    try {
      final Object? decoded = jsonDecode(s);
      if (decoded is! List<dynamic>) return <Map<String, dynamic>>[];
      return decoded.whereType<Map<String, dynamic>>().toList();
    } catch (_) {
      return <Map<String, dynamic>>[];
    }
  }
}

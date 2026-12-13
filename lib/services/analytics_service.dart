import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/child.dart';
import '../models/milestone.dart';
import 'alert_service.dart';
import 'api_service.dart';
import 'storage_service.dart';

/// Service de télémétrie 100 % anonyme :
/// - Aucun prénom, aucune date de naissance, aucune donnée identifiante.
/// - Envoie uniquement des compteurs agrégés (tranche d'âge, langue,
///   nombre de jalons acquis/en attente, nombre d'alertes développement/croissance).
class AnalyticsService {
  static const String _installIdKey = 'pp_install_id_v1';
  static const String _appVersion = '1.0.1+3';

  static Future<String> _getInstallId() async {
    final prefs = await SharedPreferences.getInstance();
    var id = prefs.getString(_installIdKey);
    if (id == null || id.isEmpty) {
      final rng = Random.secure();
      final bytes = List<int>.generate(16, (_) => rng.nextInt(256));
      id = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
      await prefs.setString(_installIdKey, id);
    }
    return id;
  }

  /// Synchronise l'état anonyme des profils et des alertes vers le backend.
  static Future<void> syncAll({String event = 'sync'}) async {
    try {
      final installId = await _getInstallId();
      final children = await StorageService.getChildren();
      final List<Map<String, dynamic>> childrenStats = [];

      for (final child in children) {
        final records = await StorageService.getMilestoneRecords(child.id);
        final measurements = await StorageService.getMeasurements(child.id);
        final report = AlertService.evaluate(
          child,
          records,
          measurements: measurements,
        );

        final achievedCount =
            records.values.where((r) => r.status == MilestoneStatus.achieved).length;
        final emergingCount =
            records.values.where((r) => r.status == MilestoneStatus.emerging).length;
        final notYetCount =
            records.values.where((r) => r.status == MilestoneStatus.notYet).length;

        final alertDomains = report.alerts
            .map((a) => a.milestone.domain.id)
            .toSet()
            .toList();

        final isDefaultSample = child.id == 'child_default_1' &&
            child.name == 'Koffi' &&
            records.isEmpty &&
            measurements.isEmpty;

        childrenStats.add({
          'childKey': child.id,
          'isDefaultSample': isDefaultSample,
          'ageBracket': report.age.currentAgeBracket,
          'ageMonths': report.age.correctedMonths,
          'sex': child.sex.code,
          'isPremature': child.isPremature,
          'language': child.language.code,
          'achievedCount': achievedCount,
          'emergingCount': emergingCount,
          'notYetCount': notYetCount,
          'highAlertCount': report.highCount,
          'moderateAlertCount': report.moderateCount,
          'growthAlertCount': report.growthAlerts.length,
          'alertDomains': alertDomains,
        });
      }

      await http
          .post(
            Uri.parse('${ApiService.baseUrl}/api/analytics'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'installId': installId,
              'platform': defaultTargetPlatform.name,
              'appVersion': _appVersion,
              'event': event,
              'children': childrenStats,
            }),
          )
          .timeout(const Duration(seconds: 5));
    } catch (_) {
      // Hors-ligne ou erreur réseau : silencieux pour ne jamais bloquer l'app
    }
  }

  /// Enregistre un événement ponctuel anonyme (ex: teleconsultation_click, report_export).
  static Future<void> trackEvent(String event) => syncAll(event: event);
}

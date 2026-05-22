import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../core/constants.dart';

/// Service for communicating with the CIRO FastAPI backend.
/// Handles all HTTP calls to the signal_layer backend for
/// simulation control, crisis management, and signal retrieval.
class ApiService {
  final String _baseUrl = ApiEndpoints.baseUrl;

  // ── SIMULATION ─────────────────────────────────────────────────

  /// Lists all available crisis scenarios from the backend.
  Future<List<Map<String, dynamic>>> listScenarios() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl${ApiEndpoints.listScenarios}'),
      ).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return List<Map<String, dynamic>>.from(data['scenarios'] ?? []);
      }
    } catch (e) {
      debugPrint('[ApiService] listScenarios error: $e');
    }
    return [];
  }

  /// Triggers a crisis scenario by name.
  Future<Map<String, dynamic>?> triggerScenario(String scenarioId) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl${ApiEndpoints.triggerScenario}/$scenarioId'),
      ).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
    } catch (e) {
      debugPrint('[ApiService] triggerScenario error: $e');
    }
    return null;
  }

  /// Seeds Phase 3 demo data directly into Firebase for fast validation.
  Future<Map<String, dynamic>?> seedPhase3() async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl${ApiEndpoints.seedPhase3}'),
      ).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
    } catch (e) {
      debugPrint('[ApiService] seedPhase3 error: $e');
    }
    return null;
  }

  /// Resets the simulation to monitoring baseline.
  Future<bool> resetSimulation() async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl${ApiEndpoints.resetSimulation}'),
      ).timeout(const Duration(seconds: 10));
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('[ApiService] resetSimulation error: $e');
      return false;
    }
  }

  /// Gets current simulation/system status.
  Future<Map<String, dynamic>?> getSimulationStatus() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl${ApiEndpoints.simulationStatus}'),
      ).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
    } catch (e) {
      debugPrint('[ApiService] getSimulationStatus error: $e');
    }
    return null;
  }

  // ── SIGNALS ────────────────────────────────────────────────────

  /// Fetches all aggregated signals (social + weather + traffic).
  Future<Map<String, dynamic>?> fetchAllSignals() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl${ApiEndpoints.allSignals}'),
      ).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
    } catch (e) {
      debugPrint('[ApiService] fetchAllSignals error: $e');
    }
    return null;
  }

  // ── CRISIS ─────────────────────────────────────────────────────

  /// Lists active crises from the backend.
  Future<List<Map<String, dynamic>>> getActiveCrises() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl${ApiEndpoints.activeCrises}'),
      ).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return List<Map<String, dynamic>>.from(data['crises'] ?? []);
      }
    } catch (e) {
      debugPrint('[ApiService] getActiveCrises error: $e');
    }
    return [];
  }

  /// Resolves a crisis by ID.
  Future<bool> resolveCrisis(String crisisId) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl${ApiEndpoints.resolveCrisis}/$crisisId'),
      ).timeout(const Duration(seconds: 10));
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('[ApiService] resolveCrisis error: $e');
      return false;
    }
  }

  /// Checks if a crisis needs escalation.
  Future<Map<String, dynamic>?> checkEscalation(String crisisId) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl${ApiEndpoints.escalationCheck}/$crisisId'),
      ).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
    } catch (e) {
      debugPrint('[ApiService] checkEscalation error: $e');
    }
    return null;
  }

  // ── UNITS ──────────────────────────────────────────────────────

  /// Lists all available rescue units.
  Future<Map<String, dynamic>?> getAvailableUnits() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl${ApiEndpoints.availableUnits}'),
      ).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
    } catch (e) {
      debugPrint('[ApiService] getAvailableUnits error: $e');
    }
    return null;
  }

  // ── DISPATCH TICKETS ──────────────────────────────────────────

  /// Lists all dispatch tickets.
  Future<Map<String, dynamic>?> getDispatchTickets() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl${ApiEndpoints.dispatchTickets}'),
      ).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
    } catch (e) {
      debugPrint('[ApiService] getDispatchTickets error: $e');
    }
    return null;
  }

  // ── HEALTH CHECK ──────────────────────────────────────────────

  /// Checks if the backend server is reachable.
  Future<bool> isBackendReachable() async {
    try {
      final response = await http.get(
        Uri.parse(_baseUrl),
      ).timeout(const Duration(seconds: 5));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}

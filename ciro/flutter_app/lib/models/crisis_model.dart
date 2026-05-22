import 'package:flutter/material.dart';
import '../core/constants.dart';

class CrisisModel {
  final String crisisId;
  final String crisisType;
  final String severity;
  final double confidence;
  final String confidenceLabel;
  final String detectedAt;
  final String affectedAreaName;
  final double affectedLat;
  final double affectedLng;
  final double affectedRadiusKm;
  final List<String> roadsBlocked;
  final int estimatedPeopleAffected;
  final String status;
  final String reasoningSummary;
  final String? planId;
  final Map<String, dynamic> predictionTimeline;

  CrisisModel({
    required this.crisisId,
    required this.crisisType,
    required this.severity,
    required this.confidence,
    required this.confidenceLabel,
    required this.detectedAt,
    required this.affectedAreaName,
    required this.affectedLat,
    required this.affectedLng,
    required this.affectedRadiusKm,
    required this.roadsBlocked,
    required this.estimatedPeopleAffected,
    required this.status,
    required this.reasoningSummary,
    this.planId,
    this.predictionTimeline = const {},
  });

  /// Parses the Firebase RTD data shape produced by the backend.
  /// The backend writes a nested `affected_area` + `impact_assessment` object.
  factory CrisisModel.fromMap(Map<dynamic, dynamic> map) {
    // Handle nested affected_area (backend format)
    final affectedArea = map['affected_area'] as Map? ?? {};
    // Handle nested impact_assessment (backend format)
    final impact = map['impact_assessment'] as Map? ?? {};
    // Handle prediction_timeline (backend format)
    final predTimeline = map['prediction_timeline'] as Map? ?? {};

    return CrisisModel(
      crisisId: map['crisis_id']?.toString() ?? '',
      crisisType: map['crisis_type']?.toString() ?? 'unknown',
      severity: map['severity']?.toString() ?? 'LOW',
      confidence: (map['confidence'] ?? 0.0) is num
          ? (map['confidence'] as num).toDouble()
          : double.tryParse('${map['confidence']}') ?? 0.0,
      confidenceLabel: map['confidence_label']?.toString() ?? 'LOW',
      detectedAt: map['detected_at']?.toString() ?? '',
      // Support both nested and flat formats
      affectedAreaName: affectedArea['name']?.toString()
          ?? map['affected_area_name']?.toString()
          ?? 'Unknown Location',
      affectedLat: affectedArea['lat'] is num
          ? (affectedArea['lat'] as num).toDouble()
          : (map['affected_lat'] is num ? (map['affected_lat'] as num).toDouble() : 0.0),
      affectedLng: affectedArea['lng'] is num
          ? (affectedArea['lng'] as num).toDouble()
          : (map['affected_lng'] is num ? (map['affected_lng'] as num).toDouble() : 0.0),
      affectedRadiusKm: affectedArea['radius_km'] is num
          ? (affectedArea['radius_km'] as num).toDouble()
          : (map['affected_radius_km'] is num ? (map['affected_radius_km'] as num).toDouble() : 1.0),
      roadsBlocked: impact['roads_blocked'] is List
          ? List<String>.from(impact['roads_blocked'])
          : (map['roads_blocked'] is List ? List<String>.from(map['roads_blocked']) : []),
      estimatedPeopleAffected: impact['estimated_people_affected'] is num
          ? (impact['estimated_people_affected'] as num).toInt()
          : (map['estimated_people_affected'] is num
              ? (map['estimated_people_affected'] as num).toInt()
              : 0),
      status: map['status']?.toString() ?? 'active',
      reasoningSummary: map['reasoning_summary']?.toString() ?? '',
      planId: map['plan_id']?.toString(),
      predictionTimeline: Map<String, dynamic>.from(predTimeline),
    );
  }

  Color get severityColor {
    switch (severity) {
      case 'CRITICAL': return AppColors.severityCritical;
      case 'HIGH':     return AppColors.severityHigh;
      case 'MEDIUM':   return AppColors.severityMedium;
      case 'LOW':      return AppColors.severityLow;
      default:         return AppColors.severityNone;
    }
  }

  String get crisisTypeLabel {
    switch (crisisType) {
      case 'urban_flooding':          return 'Urban Flooding';
      case 'road_accident':           return 'Road Accident';
      case 'heatwave':                return 'Heatwave';
      case 'infrastructure_failure':  return 'Infrastructure Failure';
      case 'earthquake':              return 'Earthquake';
      case 'landslide':               return 'Landslide';
      default:                        return 'Emergency Event';
    }
  }

  String get crisisTypeIcon {
    switch (crisisType) {
      case 'urban_flooding':          return '🌊';
      case 'road_accident':           return '🚗';
      case 'heatwave':                return '🌡️';
      case 'infrastructure_failure':  return '⚡';
      case 'earthquake':              return '🏚️';
      case 'landslide':               return '⛰️';
      default:                        return '⚠️';
    }
  }
}

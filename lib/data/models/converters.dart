import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:json_annotation/json_annotation.dart';

/// Convertit les [Timestamp] Firestore <-> [DateTime] Dart.
///
/// Usage sur un champ : `@TimestampConverter()` ou `@NullableTimestampConverter()`.
class TimestampConverter implements JsonConverter<DateTime, Object> {
  const TimestampConverter();

  @override
  DateTime fromJson(Object json) {
    if (json is Timestamp) return json.toDate();
    if (json is DateTime) return json;
    if (json is String) return DateTime.parse(json);
    if (json is int) return DateTime.fromMillisecondsSinceEpoch(json);
    throw ArgumentError('Cannot convert $json to DateTime');
  }

  @override
  Object toJson(DateTime object) => Timestamp.fromDate(object);
}

class NullableTimestampConverter implements JsonConverter<DateTime?, Object?> {
  const NullableTimestampConverter();

  @override
  DateTime? fromJson(Object? json) {
    if (json == null) return null;
    return const TimestampConverter().fromJson(json);
  }

  @override
  Object? toJson(DateTime? object) =>
      object == null ? null : const TimestampConverter().toJson(object);
}

/// Convertit les [GeoPoint] Firestore <-> Map `{latitude, longitude}`.
class GeoPointConverter
    implements JsonConverter<GeoPoint, Map<String, dynamic>> {
  const GeoPointConverter();

  @override
  GeoPoint fromJson(Map<String, dynamic> json) {
    return GeoPoint(
      (json['latitude'] as num).toDouble(),
      (json['longitude'] as num).toDouble(),
    );
  }

  @override
  Map<String, dynamic> toJson(GeoPoint object) => {
        'latitude': object.latitude,
        'longitude': object.longitude,
      };
}

/// Version nullable — utilis�e quand le champ geo est optionnel.
class NullableGeoPointConverter
    implements JsonConverter<GeoPoint?, Object?> {
  const NullableGeoPointConverter();

  @override
  GeoPoint? fromJson(Object? json) {
    if (json == null) return null;
    if (json is GeoPoint) return json; // Firestore GeoPoint natif
    if (json is Map<String, dynamic>) {
      return const GeoPointConverter().fromJson(json);
    }
    return null;
  }

  @override
  Object? toJson(GeoPoint? object) {
    if (object == null) return null;
    return const GeoPointConverter().toJson(object);
  }
}

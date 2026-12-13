import 'package:cloud_firestore/cloud_firestore.dart';

/// Converts Firestore data into plain JSON: Timestamps become ISO strings,
/// so the models can parse them with DateTime.parse.
Map<String, dynamic> firestoreToJson(Map<String, dynamic> data) =>
    _plain(data) as Map<String, dynamic>;

dynamic _plain(dynamic value) {
  if (value is Timestamp) return value.toDate().toIso8601String();
  if (value is Map) {
    return value.map<String, dynamic>((k, v) => MapEntry(k.toString(), _plain(v)));
  }
  if (value is List) return value.map(_plain).toList();
  return value;
}
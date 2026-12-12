import 'package:intl/intl.dart';

class RemarkModel {
  const RemarkModel({
    required this.remarkedBy,
    required this.remark,
    required this.tags,
    required this.date,
    required this.readBy,
  });

  final String remarkedBy;
  final String remark;
  final List<String> tags;
  final DateTime date;
  final int readBy;

  /// e.g. 08/06/2023 20:28
  String get formattedDate => DateFormat('dd/MM/yyyy HH:mm').format(date);

  factory RemarkModel.fromJson(Map<String, dynamic> json) => RemarkModel(
        remarkedBy: json['remarkedBy'] as String,
        remark: json['remark'] as String,
        tags: List<String>.from(json['tags'] as List),
        date: DateTime.parse(json['date'] as String),
        readBy: (json['readBy'] as num).toInt(),
      );
}
import 'package:equatable/equatable.dart';

class AccessCode extends Equatable {
  final String id;
  final String code;
  final bool isUsed;
  final bool isMastercardScholar;
  final DateTime createdAt;

  const AccessCode({
    required this.id,
    required this.code,
    required this.isUsed,
    required this.isMastercardScholar,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [id, code, isUsed, isMastercardScholar, createdAt];
}

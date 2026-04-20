import 'package:equatable/equatable.dart';

class Question extends Equatable {
  final String id;
  final String text;
  final String dimension; // E, I, S, N, T, F, J, P

  const Question({
    required this.id,
    required this.text,
    required this.dimension,
  });

  @override
  List<Object?> get props => [id, text, dimension];
}

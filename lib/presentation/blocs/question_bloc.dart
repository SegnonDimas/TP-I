import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'dart:math';
import '../../domain/entities/question.dart';
import '../../domain/usecases/get_questions.dart';
import '../../domain/usecases/detect_ties.dart';
import '../../domain/usecases/generate_tie_breaker_questions.dart';
import 'dart:async';

// Events
abstract class QuestionEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadQuestions extends QuestionEvent {}

class AnswerQuestion extends QuestionEvent {
  final bool isPositive;
  AnswerQuestion(this.isPositive);
  @override
  List<Object?> get props => [isPositive];
}

class GoToPreviousQuestion extends QuestionEvent {}

class RestartTest extends QuestionEvent {}

class TickTimer extends QuestionEvent {
  final int remainingSeconds;
  TickTimer(this.remainingSeconds);
  @override
  List<Object?> get props => [remainingSeconds];
}

// State
class QuestionState extends Equatable {
  final List<Question> questions;
  final List<Question> allOriginalQuestions;
  final int currentIndex;
  final int maxReachedIndex;
  final Map<int, bool> answersHistory;
  final Map<String, int> scores;
  final bool isFinished;
  final bool isLoading;
  final bool isTieBreakerMode;
  final int remainingSeconds;
  final bool isTimeUp;

  const QuestionState({
    this.questions = const [],
    this.allOriginalQuestions = const [],
    this.currentIndex = 0,
    this.maxReachedIndex = 0,
    this.answersHistory = const {},
    this.scores = const {'E': 0, 'I': 0, 'S': 0, 'N': 0, 'T': 0, 'F': 0, 'J': 0, 'P': 0},
    this.isFinished = false,
    this.isLoading = false,
    this.isTieBreakerMode = false,
    this.remainingSeconds = 1500, // 25 minutes
    this.isTimeUp = false,
  });

  bool get canGoBack => currentIndex > 0 && currentIndex > (maxReachedIndex - 3);

  @override
  List<Object?> get props => [
        questions,
        allOriginalQuestions,
        currentIndex,
        maxReachedIndex,
        answersHistory,
        scores,
        isFinished,
        isLoading,
        isTieBreakerMode,
        remainingSeconds,
        isTimeUp,
      ];

  QuestionState copyWith({
    List<Question>? questions,
    List<Question>? allOriginalQuestions,
    int? currentIndex,
    int? maxReachedIndex,
    Map<int, bool>? answersHistory,
    Map<String, int>? scores,
    bool? isFinished,
    bool? isLoading,
    bool? isTieBreakerMode,
    int? remainingSeconds,
    bool? isTimeUp,
  }) {
    return QuestionState(
      questions: questions ?? this.questions,
      allOriginalQuestions: allOriginalQuestions ?? this.allOriginalQuestions,
      currentIndex: currentIndex ?? this.currentIndex,
      maxReachedIndex: maxReachedIndex ?? this.maxReachedIndex,
      answersHistory: answersHistory ?? this.answersHistory,
      scores: scores ?? this.scores,
      isFinished: isFinished ?? this.isFinished,
      isLoading: isLoading ?? this.isLoading,
      isTieBreakerMode: isTieBreakerMode ?? this.isTieBreakerMode,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      isTimeUp: isTimeUp ?? this.isTimeUp,
    );
  }
}

// Bloc
class QuestionBloc extends Bloc<QuestionEvent, QuestionState> {
  final GetQuestions getQuestions;
  final DetectTies detectTies;
  final GenerateTieBreakerQuestions generateTieBreakerQuestions;
  Timer? _timer;

  QuestionBloc({
    required this.getQuestions,
    required this.detectTies,
    required this.generateTieBreakerQuestions,
  }) : super(const QuestionState()) {
    
    on<LoadQuestions>((event, emit) async {
      _timer?.cancel();
      _timer = null;
      emit(state.copyWith(isLoading: true));
      final questions = await getQuestions();
      emit(state.copyWith(
        questions: questions,
        allOriginalQuestions: questions,
        isLoading: false,
        currentIndex: 0,
        maxReachedIndex: 0,
        answersHistory: {},
        scores: const {'E': 0, 'I': 0, 'S': 0, 'N': 0, 'T': 0, 'F': 0, 'J': 0, 'P': 0},
        isTieBreakerMode: false,
        isFinished: false,
        remainingSeconds: 1500,
        isTimeUp: false,
      ));
    });

    on<TickTimer>((event, emit) {
      if (event.remainingSeconds <= 0) {
        _timer?.cancel();
        _timer = null;
        emit(state.copyWith(remainingSeconds: 0, isTimeUp: true));
      } else {
        emit(state.copyWith(remainingSeconds: event.remainingSeconds));
      }
    });

    on<AnswerQuestion>((event, emit) {
      if (state.isTimeUp) return;

      // Start timer on first answer
      if (state.currentIndex == 0 && state.maxReachedIndex == 0 && _timer == null) {
        _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
          add(TickTimer(state.remainingSeconds - 1));
        });
      }

      final newAnswers = Map<int, bool>.from(state.answersHistory);
      newAnswers[state.currentIndex] = event.isPositive;

      if (state.currentIndex < state.questions.length - 1) {
        final nextIndex = state.currentIndex + 1;
        emit(state.copyWith(
          currentIndex: nextIndex,
          maxReachedIndex: max(state.maxReachedIndex, nextIndex),
          answersHistory: newAnswers,
        ));
      } else {
        _timer?.cancel();
        _timer = null;
        // Finalize current set of questions
        final currentSetScores = _calculateScores(newAnswers, state.questions);
        
        // Merge with existing scores
        final mergedScores = _mergeScores(state.scores, currentSetScores, state.isTieBreakerMode);
        
        final tiedDims = detectTies(mergedScores);

        if (tiedDims.isNotEmpty) {
          final tbQuestions = generateTieBreakerQuestions(state.allOriginalQuestions, tiedDims);
          emit(state.copyWith(
            questions: tbQuestions,
            currentIndex: 0,
            maxReachedIndex: 0,
            answersHistory: {},
            scores: mergedScores,
            isTieBreakerMode: true,
          ));
        } else {
          emit(state.copyWith(
            scores: mergedScores,
            isFinished: true,
            answersHistory: newAnswers,
          ));
        }
      }
    });

    on<GoToPreviousQuestion>((event, emit) {
      if (state.canGoBack) {
        emit(state.copyWith(currentIndex: state.currentIndex - 1));
      }
    });

    on<RestartTest>((event, emit) {
      add(LoadQuestions());
    });
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }

  Map<String, int> _calculateScores(Map<int, bool> answers, List<Question> questions) {
    final scores = {'E': 0, 'I': 0, 'S': 0, 'N': 0, 'T': 0, 'F': 0, 'J': 0, 'P': 0};
    answers.forEach((index, value) {
      if (value) {
        final dim = questions[index].dimension;
        scores[dim] = (scores[dim] ?? 0) + 1;
      }
    });
    return scores;
  }

  Map<String, int> _mergeScores(Map<String, int> oldScores, Map<String, int> newScores, bool isTieBreaker) {
    if (!isTieBreaker) return newScores;
    
    final merged = Map<String, int>.from(oldScores);
    newScores.forEach((dim, value) {
        if (value > 0) {
            merged[dim] = (merged[dim] ?? 0) + value;
        }
    });
    return merged;
  }
}

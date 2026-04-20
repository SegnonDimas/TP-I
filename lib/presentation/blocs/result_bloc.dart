import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/result.dart';
import '../../domain/usecases/save_result.dart';
import '../../domain/usecases/get_results.dart';
import '../../core/utils/mbti_utils.dart';
import '../../domain/repositories/mbti_repository.dart';
import 'package:uuid/uuid.dart';

// Events
abstract class ResultEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class SaveMbtiResult extends ResultEvent {
  final Map<String, int> scores;
  final String userName;
  final String userId;
  final String? profession;
  final String? email;
  final String? whatsapp;
  final String? additionalInfo;
  final String? cohort;
  final String? school;
  final bool isMastercardScholar;
  final String status;

  SaveMbtiResult({
    required this.scores,
    required this.userName,
    required this.userId,
    this.profession,
    this.email,
    this.whatsapp,
    this.additionalInfo,
    this.cohort,
    this.school,
    this.isMastercardScholar = false,
    this.status = "completed",
  });

  @override
  List<Object?> get props => [
        scores,
        userName,
        userId,
        profession,
        email,
        whatsapp,
        additionalInfo,
        cohort,
        school,
        isMastercardScholar,
        status,
      ];
}

class LoadAllResults extends ResultEvent {}

class GenerateAccessCodeEvent extends ResultEvent {
  final bool isMastercardScholar;
  GenerateAccessCodeEvent(this.isMastercardScholar);
  @override
  List<Object?> get props => [isMastercardScholar];
}

class SearchResults extends ResultEvent {
  final String query;
  SearchResults(this.query);
  @override
  List<Object?> get props => [query];
}

class FilterByPersonality extends ResultEvent {
  final String mbtiType;
  FilterByPersonality(this.mbtiType);
  @override
  List<Object?> get props => [mbtiType.toLowerCase()];
}

class UpdateResultEvent extends ResultEvent {
  final Result result;
  UpdateResultEvent(this.result);
  @override
  List<Object?> get props => [result];
}

class DeleteResultEvent extends ResultEvent {
  final String id;
  DeleteResultEvent(this.id);
  @override
  List<Object?> get props => [id];
}

// State
abstract class ResultState extends Equatable {
  @override
  List<Object?> get props => [];
}

class ResultInitial extends ResultState {}
class ResultLoading extends ResultState {}
class ResultSaved extends ResultState {
  final String mbtiType;
  final String code;
  ResultSaved(this.mbtiType, this.code);
  @override
  List<Object?> get props => [mbtiType.toLowerCase(), code.toLowerCase()];
}
class ResultsLoaded extends ResultState {
  final List<Result> results;
  ResultsLoaded(this.results);
  @override
  List<Object?> get props => [results];
}
class AccessCodeGenerated extends ResultState {
  final String code;
  AccessCodeGenerated(this.code);
  @override
  List<Object?> get props => [code];
}

class ResultError extends ResultState {
  final String message;
  ResultError(this.message);
  @override
  List<Object?> get props => [message];
}

// Bloc
class ResultBloc extends Bloc<ResultEvent, ResultState> {
  final SaveResult saveResult;
  final GetResults getResults;
  final MbtiRepository repository;

  ResultBloc({
    required this.saveResult,
    required this.getResults,
    required this.repository,
  }) : super(ResultInitial()) {
    on<SaveMbtiResult>((event, emit) async {
      emit(ResultLoading());
      try {
        final mbtiType = _calculateMbti(event.scores);
        final code = MbtiUtils.getCode(mbtiType);
        final result = Result(
          id: const Uuid().v4(),
          userId: event.userId,
          userName: event.userName,
          profession: event.profession,
          email: event.email,
          whatsapp: event.whatsapp,
          additionalInfo: event.additionalInfo,
          cohort: event.cohort,
          school: event.school,
          isMastercardScholar: event.isMastercardScholar,
          status: event.status,
          scores: event.scores,
          mbtiType: mbtiType,
          code: code,
          date: DateTime.now(),
        );
        await saveResult(result);
        emit(ResultSaved(mbtiType, code));
      } catch (e) {
        emit(ResultError(e.toString()));
      }
    });

    on<LoadAllResults>((event, emit) async {
      emit(ResultLoading());
      try {
        final results = await getResults();
        emit(ResultsLoaded(results));
      } catch (e) {
        emit(ResultError(e.toString()));
      }
    });

    on<GenerateAccessCodeEvent>((event, emit) async {
      try {
        final code = await repository.generateAccessCode(event.isMastercardScholar);
        emit(AccessCodeGenerated(code));
        add(LoadAllResults()); // Optionally refresh or just emit a success state
      } catch (e) {
        emit(ResultError(e.toString()));
      }
    });

    on<SearchResults>((event, emit) async {
      emit(ResultLoading());
      try {
        final all = await getResults();
        final query = event.query.toLowerCase();
        final filtered = all.where((r) {
          return r.userName.toLowerCase().contains(query) ||
                 r.code.toLowerCase().contains(query);
        }).toList();
        emit(ResultsLoaded(filtered));
      } catch (e) {
        emit(ResultError(e.toString()));
      }
    });

    on<FilterByPersonality>((event, emit) async {
      emit(ResultLoading());
      try {
        // Use the type as is (usually uppercase like INTJ)
        final results = await repository.getResultsByType(event.mbtiType.toUpperCase());
        emit(ResultsLoaded(results));
      } catch (e) {
        emit(ResultError(e.toString()));
      }
    });

    on<UpdateResultEvent>((event, emit) async {
      emit(ResultLoading());
      try {
        await repository.updateResult(event.result);
        final results = await getResults();
        emit(ResultsLoaded(results));
      } catch (e) {
        emit(ResultError(e.toString()));
      }
    });

    on<DeleteResultEvent>((event, emit) async {
      emit(ResultLoading());
      try {
        await repository.deleteResult(event.id);
        final results = await getResults();
        emit(ResultsLoaded(results));
      } catch (e) {
        emit(ResultError(e.toString()));
      }
    });
  }

  String _calculateMbti(Map<String, int> scores) {
    String type = '';
    type += (scores['E'] ?? 0) >= (scores['I'] ?? 0) ? 'E' : 'I';
    type += (scores['S'] ?? 0) >= (scores['N'] ?? 0) ? 'S' : 'N';
    type += (scores['T'] ?? 0) >= (scores['F'] ?? 0) ? 'T' : 'F';
    type += (scores['J'] ?? 0) >= (scores['P'] ?? 0) ? 'J' : 'P';
    return type;
  }
}

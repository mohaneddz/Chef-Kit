import 'package:chefkit/domain/cooking/cooking_companion.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

typedef CompanionLine = ({String text, bool isMine});

class CompanionState extends Equatable {
  final List<CompanionLine> lines;
  final bool isAsking;

  /// Why the last question has no answer.
  final CompanionProblem? problem;

  const CompanionState({
    this.lines = const [],
    this.isAsking = false,
    this.problem,
  });

  @override
  List<Object?> get props => [lines, isAsking, problem];
}

/// One conversation about one dish.
class CompanionCubit extends Cubit<CompanionState> {
  final CookingCompanion companion;
  final CompanionDish dish;
  String _question = '';
  String _language = 'en';

  CompanionCubit({required this.companion, required this.dish})
    : super(const CompanionState());

  /// The answer, or null when there is none.
  Future<String?> ask(String question, String language) async {
    final asked = question.trim();
    if (asked.isEmpty || state.isAsking) return null;
    _question = asked;
    _language = language;
    return _send([...state.lines, (text: asked, isMine: true)]);
  }

  /// Sends the unanswered question again.
  Future<String?> retry() async {
    if (state.problem == null || state.isAsking) return null;
    return _send(state.lines);
  }

  Future<String?> _send(List<CompanionLine> lines) async {
    emit(CompanionState(lines: lines, isAsking: true));
    try {
      final answer = await companion.ask(
        dish: dish,
        question: _question,
        language: _language,
      );
      if (isClosed) return null;
      emit(CompanionState(lines: [...lines, (text: answer, isMine: false)]));
      return answer;
    } on CompanionFailure catch (failure) {
      if (!isClosed) {
        emit(CompanionState(lines: lines, problem: failure.problem));
      }
      return null;
    }
  }
}

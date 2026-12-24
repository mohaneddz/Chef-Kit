import 'package:equatable/equatable.dart';

abstract class SearchEvent extends Equatable {
  const SearchEvent();

  @override
  List<Object?> get props => [];
}

class SearchQueryChanged extends SearchEvent {
  final String query;

  const SearchQueryChanged(this.query);

  @override
  List<Object?> get props => [query];
}

class SearchTimeLimitChanged extends SearchEvent {
  final int? minutes;

  const SearchTimeLimitChanged(this.minutes);

  @override
  List<Object?> get props => [minutes];
}

class ClearSearch extends SearchEvent {}

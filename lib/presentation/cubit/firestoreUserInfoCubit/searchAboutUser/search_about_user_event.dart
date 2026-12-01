part of 'search_about_user_bloc.dart';

abstract class SearchAboutUserEvent extends Equatable {
  const SearchAboutUserEvent();

  @override
  List<Object> get props => [];
}

class FindSpecificUser extends SearchAboutUserEvent {
  final String name;
  final bool searchForSingleLetter;
  const FindSpecificUser(this.name, {this.searchForSingleLetter = false});
  @override
  List<Object> get props => [name];
}

class UpdateUser extends SearchAboutUserEvent {
  final List<UserPersonalInfo> users;
  final int generation;

  const UpdateUser(this.users, {required this.generation});
  @override
  List<Object> get props => [users, generation];
}

class ClearUserSearch extends SearchAboutUserEvent {
  const ClearUserSearch();
}

class SearchAboutUserFailedEvent extends SearchAboutUserEvent {
  final String error;
  final int generation;

  const SearchAboutUserFailedEvent(this.error, this.generation);

  @override
  List<Object> get props => [error, generation];
}

import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:stalkbook/data/models/parent_classes/without_sub_classes/user_personal_info.dart';
import 'package:stalkbook/domain/use_cases/user/search_about_user.dart';

part 'search_about_user_event.dart';
part 'search_about_user_state.dart';

class SearchAboutUserBloc
    extends Bloc<SearchAboutUserEvent, SearchAboutUserState> {
  final SearchAboutUserUseCase _searchAboutUserUseCase;
  StreamSubscription<List<UserPersonalInfo>>? _searchSubscription;
  int _activeSearch = 0;

  SearchAboutUserBloc(this._searchAboutUserUseCase)
      : super(SearchAboutUserInitial()) {
    on<FindSpecificUser>(_onFindSpecificUser);
    on<UpdateUser>(_onUpdateUser);
    on<ClearUserSearch>(_onClearUserSearch);
    on<SearchAboutUserFailedEvent>((event, emit) {
      if (event.generation == _activeSearch) {
        emit(SearchAboutUserFailed(event.error));
      }
    });
  }

  static SearchAboutUserBloc get(BuildContext context) =>
      BlocProvider.of(context);

  Future<void> _onFindSpecificUser(
    FindSpecificUser event,
    Emitter<SearchAboutUserState> emit,
  ) async {
    final generation = ++_activeSearch;
    final previousSubscription = _searchSubscription;
    _searchSubscription = null;
    await previousSubscription?.cancel();
    if (generation != _activeSearch || emit.isDone) return;

    emit(SearchAboutUserBlocLoading());
    _searchSubscription = _searchAboutUserUseCase
        .call(
          paramsOne: event.name,
          paramsTwo: event.searchForSingleLetter,
        )
        .listen(
          (users) {
            if (generation == _activeSearch && !isClosed) {
              add(UpdateUser(users, generation: generation));
            }
          },
          onError: (Object error) {
            if (generation == _activeSearch && !isClosed) {
              add(SearchAboutUserFailedEvent(error.toString(), generation));
            }
          },
        );
  }

  void _onUpdateUser(
    UpdateUser event,
    Emitter<SearchAboutUserState> emit,
  ) {
    if (event.generation != _activeSearch) return;
    emit(SearchAboutUserBlocLoaded(users: event.users));
  }

  Future<void> _onClearUserSearch(
    ClearUserSearch event,
    Emitter<SearchAboutUserState> emit,
  ) async {
    final generation = ++_activeSearch;
    final previousSubscription = _searchSubscription;
    _searchSubscription = null;
    await previousSubscription?.cancel();
    if (generation == _activeSearch && !emit.isDone) {
      emit(const SearchAboutUserBlocLoaded());
    }
  }

  @override
  Future<void> close() async {
    ++_activeSearch;
    await _searchSubscription?.cancel();
    await super.close();
  }
}

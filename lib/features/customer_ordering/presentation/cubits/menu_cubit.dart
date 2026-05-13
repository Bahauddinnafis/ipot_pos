import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/menu_entities.dart';
import '../../domain/repositories/customer_ordering_repository.dart';

class MenuState {
  const MenuState({this.isLoading = false, this.menuData, this.errorMessage});

  final bool isLoading;
  final MenuData? menuData;
  final String? errorMessage;

  MenuState copyWith({
    bool? isLoading,
    MenuData? menuData,
    String? errorMessage,
  }) {
    return MenuState(
      isLoading: isLoading ?? this.isLoading,
      menuData: menuData ?? this.menuData,
      errorMessage: errorMessage,
    );
  }
}

class MenuCubit extends Cubit<MenuState> {
  MenuCubit(this._repository) : super(const MenuState());

  final CustomerOrderingRepository _repository;

  Future<void> loadMenu(String tableId) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));
    try {
      final menuData = await _repository.fetchMenu(tableId);
      emit(state.copyWith(isLoading: false, menuData: menuData));
    } catch (error) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: 'Could not load the menu: $error',
        ),
      );
    }
  }
}
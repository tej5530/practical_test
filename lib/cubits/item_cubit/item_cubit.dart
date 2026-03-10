import 'package:flutter_bloc/flutter_bloc.dart';
import '../../repositories/item_repository.dart';
import 'item_state.dart';

class ItemCubit extends Cubit<ItemState> {
  final ItemRepository _repository;

  ItemCubit({required ItemRepository repository})
      : _repository = repository,
        super(const ItemInitial());

  Future<void> loadItems() async {
    emit(const ItemLoading());
    try {
      final items = await _repository.getItems();
      emit(ItemLoaded(items));
    } catch (e) {
      emit(ItemError(e.toString()));
    }
  }

  Future<void> deleteItem(int id) async {
    try {
      await _repository.deleteItem(id);
      await loadItems();
    } catch (e) {
      emit(ItemError(e.toString()));
    }
  }
}

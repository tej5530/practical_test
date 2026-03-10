import '../../models/item_model.dart';

sealed class ItemState {
  const ItemState();
}

class ItemInitial extends ItemState {
  const ItemInitial();
}

class ItemLoading extends ItemState {
  const ItemLoading();
}

class ItemLoaded extends ItemState {
  final List<ItemModel> items;

  const ItemLoaded(this.items);
}

class ItemError extends ItemState {
  final String message;

  const ItemError(this.message);
}

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:practical_test/cubits/item_cubit/item_cubit.dart';
import 'package:practical_test/cubits/item_cubit/item_state.dart';
import 'package:practical_test/models/item_model.dart';
import 'package:practical_test/repositories/item_repository.dart';

import 'item_cubit_test.mocks.dart';

@GenerateMocks([ItemRepository])
void main() {
  late MockItemRepository mockRepository;
  late ItemCubit itemCubit;

  final testItems = [
    const ItemModel(
      id: 1,
      title: 'Test Item 1',
      description: 'Description 1',
      price: 9.99,
    ),
    const ItemModel(
      id: 2,
      title: 'Test Item 2',
      description: 'Description 2',
      price: 19.99,
    ),
  ];

  setUp(() {
    mockRepository = MockItemRepository();
    itemCubit = ItemCubit(repository: mockRepository);
  });

  tearDown(() {
    itemCubit.close();
  });

  group('ItemCubit', () {
    test('initial state is ItemInitial', () {
      expect(itemCubit.state, isA<ItemInitial>());
    });

    blocTest<ItemCubit, ItemState>(
      'emits [ItemLoading, ItemLoaded] when loadItems succeeds',
      build: () {
        when(mockRepository.getItems()).thenAnswer((_) async => testItems);
        return ItemCubit(repository: mockRepository);
      },
      act: (cubit) => cubit.loadItems(),
      expect: () => [
        isA<ItemLoading>(),
        isA<ItemLoaded>(),
      ],
      verify: (_) {
        verify(mockRepository.getItems()).called(1);
      },
    );

    blocTest<ItemCubit, ItemState>(
      'emits [ItemLoading, ItemError] when loadItems fails',
      build: () {
        when(mockRepository.getItems()).thenThrow(Exception('Network error'));
        return ItemCubit(repository: mockRepository);
      },
      act: (cubit) => cubit.loadItems(),
      expect: () => [
        isA<ItemLoading>(),
        isA<ItemError>(),
      ],
      verify: (_) {
        verify(mockRepository.getItems()).called(1);
      },
    );

    blocTest<ItemCubit, ItemState>(
      'ItemLoaded contains correct data when loadItems succeeds',
      build: () {
        when(mockRepository.getItems()).thenAnswer((_) async => testItems);
        return ItemCubit(repository: mockRepository);
      },
      act: (cubit) => cubit.loadItems(),
      expect: () => [
        isA<ItemLoading>(),
        predicate<ItemState>((state) {
          if (state is ItemLoaded) {
            return state.items.length == 2 &&
                state.items[0].id == 1 &&
                state.items[0].title == 'Test Item 1' &&
                state.items[0].price == 9.99 &&
                state.items[1].id == 2 &&
                state.items[1].title == 'Test Item 2';
          }
          return false;
        }),
      ],
    );
  });
}

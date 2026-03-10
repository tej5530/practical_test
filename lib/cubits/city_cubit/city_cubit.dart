import 'package:flutter_bloc/flutter_bloc.dart';
import '../../repositories/city_repository.dart';
import 'city_state.dart';

/// Manages the saved city list and multi-select action mode.
///
/// Persists changes via [CityRepository] (SharedPreferences) so the list
/// survives app restarts.
class CityCubit extends Cubit<CityState> {
  final CityRepository _repository;

  CityCubit({required CityRepository repository})
      : _repository = repository,
        super(const CityInitial());

  /// Loads the saved city list from storage and emits [CityLoaded].
  /// Called once on app start.
  void loadCities() {
    final cities = _repository.getCities();
    emit(CityLoaded(cities: cities));
  }

  /// Adds [city] to the list if it is not blank and not already saved.
  /// Persists the updated list immediately.
  Future<void> addCity(String city) async {
    final s = state;
    if (s is! CityLoaded) return;

    final trimmed = city.trim();
    // Ignore blank input or duplicates
    if (trimmed.isEmpty || s.cities.contains(trimmed)) return;

    final updated = [...s.cities, trimmed];
    await _repository.saveCities(updated);
    emit(s.copyWith(cities: updated));
  }

  /// Enters action (multi-select) mode with [city] as the first selection.
  /// Triggered by a long-press on a city card.
  void enableActionMode(String city) {
    final s = state;
    if (s is! CityLoaded) return;
    emit(s.copyWith(isActionMode: true, selected: {city}));
  }

  /// Toggles the selection of [city] in action mode.
  /// Exits action mode automatically if the last selected city is deselected.
  void toggleSelection(String city) {
    final s = state;
    if (s is! CityLoaded || !s.isActionMode) return;

    final selected = Set<String>.from(s.selected);
    selected.contains(city) ? selected.remove(city) : selected.add(city);

    emit(s.copyWith(
      selected: selected,
      // Exit action mode when nothing is selected
      isActionMode: selected.isNotEmpty,
    ));
  }

  /// Exits action mode and clears all selections without deleting anything.
  void exitActionMode() {
    final s = state;
    if (s is! CityLoaded) return;
    emit(s.copyWith(isActionMode: false, selected: const <String>{}));
  }

  /// Deletes all currently selected cities from the list and persists the change.
  /// Exits action mode after deletion.
  Future<void> deleteSelected() async {
    final s = state;
    if (s is! CityLoaded || s.selected.isEmpty) return;

    final updated = s.cities.where((c) => !s.selected.contains(c)).toList();
    await _repository.saveCities(updated);

    // Emit fresh state with no selection or action mode
    emit(CityLoaded(cities: updated));
  }
}

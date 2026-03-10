/// All possible states for [CityCubit].
sealed class CityState {
  const CityState();
}

/// The cubit has not yet loaded the city list from storage.
class CityInitial extends CityState {
  const CityInitial();
}

/// The city list has been loaded and is ready to display.
///
/// [cities]       — ordered list of saved city names.
/// [selected]     — set of city names currently selected in action mode.
/// [isActionMode] — true when the user has long-pressed to enter multi-select mode.
class CityLoaded extends CityState {
  final List<String> cities;
  final Set<String> selected;
  final bool isActionMode;

  const CityLoaded({
    required this.cities,
    this.selected = const <String>{},
    this.isActionMode = false,
  });

  /// Returns a copy of this state with the given fields replaced.
  CityLoaded copyWith({
    List<String>? cities,
    Set<String>? selected,
    bool? isActionMode,
  }) {
    return CityLoaded(
      cities: cities ?? this.cities,
      selected: selected ?? this.selected,
      isActionMode: isActionMode ?? this.isActionMode,
    );
  }
}

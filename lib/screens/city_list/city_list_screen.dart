import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../cubits/city_cubit/city_cubit.dart';
import '../../cubits/city_cubit/city_state.dart';
import '../add_city/add_city_screen.dart';
import '../weather_info/wether_info_screen.dart';

/// Home screen that displays the user's saved city list.
///
/// Features:
/// - Tap a city card to open its weather info.
/// - Long-press a card to enter action (multi-select) mode.
/// - In action mode, tap cards to toggle selection; press delete to remove.
/// - System back button exits action mode instead of leaving the screen.
/// - FAB navigates to [AddCityScreen].
class CityListScreen extends StatelessWidget {
  const CityListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CityCubit, CityState>(
      builder: (context, state) {
        return switch (state) {
          // Show a spinner while the cubit loads cities from SharedPreferences
          CityInitial() => const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            ),
          CityLoaded(:final cities, :final selected, :final isActionMode) =>
            _buildScaffold(context, cities, selected, isActionMode),
        };
      },
    );
  }

  Widget _buildScaffold(
    BuildContext context,
    List<String> cities,
    Set<String> selected,
    bool isActionMode,
  ) {
    return PopScope(
      // Prevent back navigation while in action mode; exit it instead
      canPop: !isActionMode,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.read<CityCubit>().exitActionMode();
      },
      child: Scaffold(
        appBar: isActionMode
            ? _actionModeAppBar(context, selected.length)
            : _normalAppBar(),
        body: cities.isEmpty
            ? _emptyState()
            : _cityList(context, cities, selected, isActionMode),
        // Hide FAB during action mode to keep the UI focused on selection
        floatingActionButton: isActionMode
            ? null
            : FloatingActionButton(
                onPressed: () => _navigateToAddCity(context),
                child: const Icon(Icons.add),
              ),
      ),
    );
  }

  /// Standard AppBar shown when no cities are selected.
  AppBar _normalAppBar() => AppBar(
        title: const Text('My Cities'),
        centerTitle: true,
      );

  /// Contextual AppBar shown during multi-select mode.
  /// Displays the selection count and a delete action.
  AppBar _actionModeAppBar(BuildContext context, int count) => AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.read<CityCubit>().exitActionMode(),
        ),
        title: Text('$count selected'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete),
            tooltip: 'Delete selected',
            onPressed: () => _confirmDelete(context, count),
          ),
        ],
      );

  /// Shown when the saved city list is empty.
  Widget _emptyState() => const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.location_city, size: 80, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'No cities yet',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            SizedBox(height: 8),
            Text(
              'Tap + to add a city',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );

  /// Builds the scrollable list of [_CityCard] widgets.
  Widget _cityList(
    BuildContext context,
    List<String> cities,
    Set<String> selected,
    bool isActionMode,
  ) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: cities.length,
      itemBuilder: (context, index) {
        final city = cities[index];
        final isSelected = selected.contains(city);
        return _CityCard(
          city: city,
          isSelected: isSelected,
          isActionMode: isActionMode,
          onTap: () {
            if (isActionMode) {
              // In action mode: toggle this city's selection
              context.read<CityCubit>().toggleSelection(city);
            } else {
              // Normal mode: open weather details for this city
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => WeatherInfoScreen(city: city),
                ),
              );
            }
          },
          // Long-press only available outside action mode to enter it
          onLongPress: isActionMode
              ? null
              : () => context.read<CityCubit>().enableActionMode(city),
        );
      },
    );
  }

  void _navigateToAddCity(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddCityScreen()),
    );
  }

  /// Shows a confirmation dialog before permanently deleting selected cities.
  void _confirmDelete(BuildContext context, int count) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete cities'),
        content: Text('Remove $count ${count == 1 ? 'city' : 'cities'}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<CityCubit>().deleteSelected();
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

/// A single city row card used in [CityListScreen].
///
/// Renders differently depending on [isActionMode]:
/// - Normal mode: location pin icon + chevron.
/// - Action mode: checkbox icon indicating selection state.
class _CityCard extends StatelessWidget {
  final String city;
  final bool isSelected;
  final bool isActionMode;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  const _CityCard({
    required this.city,
    required this.isSelected,
    required this.isActionMode,
    required this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Card(
        // Highlight card when selected
        color: isSelected
            ? Theme.of(context).colorScheme.primaryContainer
            : null,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
            child: Row(
              children: [
                if (isActionMode)
                  // Show filled/outlined circle to indicate selection
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Icon(
                      isSelected
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                      color: isSelected
                          ? Theme.of(context).colorScheme.primary
                          : Colors.grey,
                    ),
                  )
                else
                  const Padding(
                    padding: EdgeInsets.only(right: 12),
                    child: Icon(Icons.location_on, color: Colors.blueAccent),
                  ),
                Expanded(
                  child: Text(
                    city,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
                if (!isActionMode)
                  const Icon(Icons.chevron_right, color: Colors.grey),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

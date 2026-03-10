import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../cubits/city_cubit/city_cubit.dart';
import '../../cubits/city_cubit/city_state.dart';

/// Screen for adding a new city to the saved list.
///
/// Validates that the input is non-blank and not already in the list,
/// then delegates persistence to [CityCubit.addCity] before popping.
class AddCityScreen extends StatefulWidget {
  const AddCityScreen({super.key});

  @override
  State<AddCityScreen> createState() => _AddCityScreenState();
}

class _AddCityScreenState extends State<AddCityScreen> {
  final _controller = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    // Always dispose controllers to avoid memory leaks
    _controller.dispose();
    super.dispose();
  }

  /// Validates the form and, if valid, saves the city then closes this screen.
  Future<void> _save(BuildContext context) async {
    if (!_formKey.currentState!.validate()) return;
    await context.read<CityCubit>().addCity(_controller.text);
    // Guard against async gaps where the widget may have been unmounted
    if (context.mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add City'),
        centerTitle: true,
      ),
      body: BlocBuilder<CityCubit, CityState>(
        builder: (context, state) {
          // Read the current city list to enable duplicate detection in the validator
          final existingCities =
              state is CityLoaded ? state.cities : <String>[];

          return Padding(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 24),
                  const Icon(
                    Icons.add_location_alt,
                    size: 64,
                    color: Colors.blueAccent,
                  ),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: _controller,
                    autofocus: true,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.done,
                    // Allow saving via the keyboard's done/submit action
                    onFieldSubmitted: (_) => _save(context),
                    decoration: const InputDecoration(
                      labelText: 'City name',
                      hintText: 'e.g. London, Tokyo, Mumbai',
                      prefixIcon: Icon(Icons.location_city),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      final trimmed = value?.trim() ?? '';
                      if (trimmed.isEmpty) return 'Please enter a city name';
                      // Reject duplicates before making any network call
                      if (existingCities.contains(trimmed)) {
                        return '$trimmed is already in your list';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: () => _save(context),
                    icon: const Icon(Icons.check),
                    label: const Text('Add City'),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

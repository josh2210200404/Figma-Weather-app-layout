import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';

import '../../core/models/city.dart';
import '../../core/stores/weather_store.dart';

class CitySearchBar extends StatefulWidget {
  final WeatherStore store;
  final ValueChanged<City> onSelected;
  const CitySearchBar({
    super.key,
    required this.store,
    required this.onSelected,
  });

  @override
  State<CitySearchBar> createState() => _CitySearchBarState();
}

class _CitySearchBarState extends State<CitySearchBar> {
  late final TextEditingController _textController;

  WeatherStore get store => widget.store;
  ValueChanged<City> get onSelected => widget.onSelected;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController();
    // Listen to store changes to update the text field when a city is selected
    _textController.addListener(_onTextControllerChanged);
  }

  @override
  void dispose() {
    _textController.removeListener(_onTextControllerChanged);
    _textController.dispose();
    super.dispose();
  }

  void _onTextControllerChanged() {
    // Only update the store if the text is different to avoid infinite loops
    if (_textController.text != store.query.value) {
      store.setQuerySafe(_textController.text);
    }
    // Trigger a rebuild to show/hide the clear button
    setState(() {});
  }

  void _onCityTapped(City city) {
    // Set the selected city name in the text field
    _textController.text = '${city.name}, ${city.country}';
    // Clear suggestions by clearing the query after a brief delay
    // This allows the UI to update with the selected city name first
    Future.microtask(() => store.setQuerySafe(''));
    // Call the original onSelected callback
    onSelected(city);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _textController,
          decoration: InputDecoration(
            hintText: 'Search city',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _textController.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _textController.clear();
                      store.setQuerySafe('');
                    },
                  )
                : null,
            border: const OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(12)),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Observer(
          builder: (_) {
            // Show error message if present
            if (store.error.value != null && store.error.value!.isNotEmpty) {
              return Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(top: 8),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Error loading suggestions:',
                      style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      store.error.value!,
                      style: const TextStyle(color: Colors.red),
                    ),
                    if (store.error.value!.contains(
                      'service is temporarily',
                    )) ...[
                      const SizedBox(height: 8),
                      const Text(
                        'This is usually a temporary issue. Please wait a moment and try again.',
                        style: TextStyle(
                          color: Colors.red,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                    if (store.error.value!.contains('API key')) ...[
                      const SizedBox(height: 8),
                      const Text(
                        'Please check your WeatherAPI.com API key in main.dart',
                        style: TextStyle(
                          color: Colors.red,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ],
                ),
              );
            }

            final items = store.suggestions;
            if (store.query.value.isEmpty || items.isEmpty) {
              return const SizedBox.shrink();
            }
            return Material(
              elevation: 1,
              borderRadius: const BorderRadius.all(Radius.circular(12)),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 200),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final c = items[index];
                    return ListTile(
                      leading: const Icon(Icons.location_city),
                      title: Text('${c.name}, ${c.country}'),
                      onTap: () => _onCityTapped(c),
                    );
                  },
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

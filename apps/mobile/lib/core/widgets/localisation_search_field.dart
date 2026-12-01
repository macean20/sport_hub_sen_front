import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../theme/app_theme.dart';

class LocalisationSearchField extends StatefulWidget {
  final TextEditingController controller;
  final String hintText;
  final bool isDark;

  const LocalisationSearchField({
    super.key,
    required this.controller,
    this.hintText = 'Rechercher une ville ou adresse...',
    this.isDark = true,
  });

  @override
  State<LocalisationSearchField> createState() =>
      _LocalisationSearchFieldState();
}

class _LocalisationSearchFieldState extends State<LocalisationSearchField> {
  final _dio = Dio();
  final _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;

  List<Map<String, dynamic>> _suggestions = [];
  bool _isLoading = false;

  @override
  void dispose() {
    _removeOverlay();
    super.dispose();
  }

  Future<void> _search(String query) async {
    if (query.length < 3) {
      _removeOverlay();
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await _dio.get(
        'https://nominatim.openstreetmap.org/search',
        queryParameters: {
          'q': query,
          'format': 'json',
          'limit': 5,
          'addressdetails': 1,
        },
        options: Options(headers: {'Accept-Language': 'fr'}),
      );
      print('NOMINATIM RESPONSE: ${response.data}'); // ← ajout
      print('SUGGESTIONS COUNT: ${(response.data as List).length}'); // ← ajout

      final results = (response.data as List).map((item) {
        final address = item['address'] as Map<String, dynamic>;
        final city =
            address['city'] ??
            address['town'] ??
            address['village'] ??
            address['county'] ??
            '';
        final country = address['country'] ?? '';
        final displayName = item['display_name'] as String;

        return {
          'label': city.isNotEmpty ? '$city, $country' : displayName,
          'city': city.isNotEmpty ? city : displayName,
        };
      }).toList();

      setState(() {
        _suggestions = results;
        _isLoading = false;
      });

      if (results.isNotEmpty) {
        _showOverlay();
      } else {
        _removeOverlay();
      }
    } catch (_) {
      setState(() => _isLoading = false);
      _removeOverlay();
    }
  }

  void _showOverlay() {
    _removeOverlay();

    final overlay = Overlay.of(context);
    _overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        width: 350,
        child: CompositedTransformFollower(
          link: _layerLink,
          showWhenUnlinked: false,
          offset: const Offset(0, 56),
          child: Material(
            elevation: 8,
            borderRadius: BorderRadius.circular(12),
            // color: AppColors.surface,
            color: widget.isDark ? AppColors.surface : Colors.white,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 8),
              shrinkWrap: true,
              itemCount: _suggestions.length,
              separatorBuilder: (_, __) =>
                  const Divider(height: 1, color: Colors.white10),
              itemBuilder: (context, index) {
                final s = _suggestions[index];
                return ListTile(
                  dense: true,
                  leading: const Icon(
                    Icons.location_on_outlined,
                    color: AppColors.primary,
                    size: 18,
                  ),
                  title: Text(
                    s['label'] as String,
                    style: TextStyle(
                      color: widget.isDark ? Colors.white : Colors.black87,
                      fontSize: 13,
                    ),
                  ),
                  onTap: () {
                    widget.controller.text = s['city'] as String;
                    _removeOverlay();
                    setState(() => _suggestions = []);
                  },
                );
              },
            ),
          ),
        ),
      ),
    );

    overlay.insert(_overlayEntry!);
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: TextField(
        controller: widget.controller,
        onChanged: _search,
        onTapOutside: (_) => _removeOverlay(),
        style: TextStyle(
          color: widget.isDark ? Colors.white : Colors.black87, // ← ajout
        ),
        decoration: InputDecoration(
          hintText: widget.hintText,
          hintStyle: TextStyle(
            color: widget.isDark
                ? AppColors.textSecondary
                : Colors.grey.shade500,
          ),
          prefixIcon: Icon(
            Icons.location_on_outlined,
            color: AppColors.textSecondary,
          ),
          filled: true,
          fillColor: widget.isDark ? null : Colors.grey.shade100, // ← ajout
          border: widget.isDark
              ? null
              : OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
          suffixIcon: _isLoading
              ? const Padding(
                  padding: EdgeInsets.all(12),
                  child: SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.primary,
                    ),
                  ),
                )
              : null,
        ),
      ),
    );
  }
}

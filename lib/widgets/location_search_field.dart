import 'dart:async';
import 'package:flutter/material.dart';
import '../config/typography.dart';
import '../services/location/nominatim_service.dart';
import '../screens/location/location_picker_screen.dart';

/// A Google Maps-style search field with live dropdown suggestions.
/// Uses an Overlay so the dropdown renders outside the dialog's scroll view,
/// avoiding the RenderShrinkWrappingViewport intrinsic-dimensions crash.
class LocationSearchField extends StatefulWidget {
  final String label;
  final String hint;
  final IconData prefixIcon;
  final String? countryCode;
  final void Function(NominatimLocation location) onLocationSelected;
  final void Function()? onCleared;
  final bool enableMapPicker;

  const LocationSearchField({
    Key? key,
    required this.label,
    required this.hint,
    required this.prefixIcon,
    required this.onLocationSelected,
    this.countryCode,
    this.onCleared,
    this.enableMapPicker = true,
  }) : super(key: key);

  @override
  State<LocationSearchField> createState() => _LocationSearchFieldState();
}

class _LocationSearchFieldState extends State<LocationSearchField> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  final _layerLink = LayerLink();
  Timer? _debounce;
  OverlayEntry? _overlayEntry;

  List<NominatimLocation> _suggestions = [];
  bool _isSearching = false;
  bool _isSelected = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      if (!_focusNode.hasFocus) {
        _removeOverlay();
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _removeOverlay();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  void _showOverlay() {
    _removeOverlay();
    if (_suggestions.isEmpty) return;

    final renderBox = context.findRenderObject() as RenderBox?;
    if (renderBox == null) return;
    final size = renderBox.size;

    _overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        width: size.width,
        child: CompositedTransformFollower(
          link: _layerLink,
          showWhenUnlinked: false,
          offset: Offset(0, size.height + 2),
          child: Material(
            elevation: 6,
            borderRadius: BorderRadius.circular(8),
            child: _SuggestionList(
              suggestions: _suggestions,
              onSelect: _selectSuggestion,
            ),
          ),
        ),
      ),
    );

    Overlay.of(context).insert(_overlayEntry!);
  }

  void _onTextChanged(String value) {
    if (_isSelected) {
      setState(() {
        _isSelected = false;
        _suggestions = [];
      });
      _removeOverlay();
      widget.onCleared?.call();
    }

    _debounce?.cancel();

    if (value.trim().length < 3) {
      setState(() {
        _suggestions = [];
        _isSearching = false;
      });
      _removeOverlay();
      return;
    }

    setState(() => _isSearching = true);

    _debounce = Timer(const Duration(milliseconds: 600), () async {
      if (!mounted) return;
      final results = await NominatimService.searchLocation(
        query: value.trim(),
        countryCode: widget.countryCode,
        limit: 6,
      );
      if (!mounted) return;
      setState(() {
        _suggestions = results;
        _isSearching = false;
      });
      _showOverlay();
    });
  }

  void _selectSuggestion(NominatimLocation location) {
    final parts = location.displayName.split(',');
    final shortName = parts.take(2).join(',').trim();

    _controller.text = shortName;
    _focusNode.unfocus();
    _removeOverlay();

    setState(() {
      _isSelected = true;
      _suggestions = [];
      _isSearching = false;
    });

    widget.onLocationSelected(location);
  }

  void _clear() {
    _controller.clear();
    _removeOverlay();
    setState(() {
      _isSelected = false;
      _suggestions = [];
      _isSearching = false;
    });
    widget.onCleared?.call();
  }

  Future<void> _openMapPicker() async {
    final result = await Navigator.of(context).push<Map<String, dynamic>>(
      MaterialPageRoute(
        builder: (context) => LocationPickerScreen(
          title: widget.label,
          initialLocationName: _controller.text.isNotEmpty ? _controller.text : null,
        ),
      ),
    );

    if (result != null) {
      final location = NominatimLocation(
        latitude: result['latitude'] as double,
        longitude: result['longitude'] as double,
        displayName: result['displayName'] as String,
        address: NominatimAddress(),
        type: 'location',
        importance: 0.5,
      );

      _selectSuggestion(location);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          widget.label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 8),
        CompositedTransformTarget(
          link: _layerLink,
          child: TextField(
            controller: _controller,
            focusNode: _focusNode,
            onChanged: _onTextChanged,
            decoration: InputDecoration(
              hintText: widget.hint,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              filled: true,
              fillColor: Colors.blue.shade50,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(
                  color: Theme.of(context).colorScheme.primary,
                  width: 2,
                ),
              ),
              prefixIcon: Icon(widget.prefixIcon),
              suffixIcon: _isSearching
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : _isSelected
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.check_circle, color: Colors.green),
                            IconButton(
                              icon: const Icon(Icons.close, size: 18),
                              onPressed: _clear,
                              tooltip: 'Clear',
                            ),
                          ],
                        )
                      : _controller.text.isNotEmpty
                          ? Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (widget.enableMapPicker)
                                  IconButton(
                                    icon: const Icon(Icons.map, size: 18),
                                    onPressed: _openMapPicker,
                                    tooltip: 'Open Map',
                                  ),
                                IconButton(
                                  icon: const Icon(Icons.close, size: 18),
                                  onPressed: _clear,
                                ),
                              ],
                            )
                          : widget.enableMapPicker
                              ? IconButton(
                                  icon: const Icon(Icons.map, size: 18),
                                  onPressed: _openMapPicker,
                                  tooltip: 'Open Map',
                                )
                              : null,
            ),
          ),
        ),
        // Confirmed coordinates display
        if (_isSelected)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              children: [
                Icon(Icons.gps_fixed, size: 13, color: Colors.green.shade700),
                const SizedBox(width: 4),
                Text(
                  'Location confirmed',
                  style: AppTypography.caption(context, color: Colors.green.shade700, weight: FontWeight.w500),
                ),
              ],
            ),
          ),
        // No results hint
        if (!_isSelected &&
            !_isSearching &&
            _suggestions.isEmpty &&
            _controller.text.trim().length >= 3)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              'No results found. Try a different name or use the map.',
              style: AppTypography.caption(context, color: Colors.red.shade400),
            ),
          ),
      ],
    );
  }
}

/// Separate stateless widget for the suggestion list — avoids setState
/// being called on a widget that's inside an Overlay (different tree).
class _SuggestionList extends StatelessWidget {
  final List<NominatimLocation> suggestions;
  final void Function(NominatimLocation) onSelect;

  const _SuggestionList({
    required this.suggestions,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(suggestions.length, (index) {
          final loc = suggestions[index];
          final parts = loc.displayName.split(',');
          final title = parts.first.trim();
          final subtitle = parts.skip(1).take(3).join(',').trim();
          final isLast = index == suggestions.length - 1;

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              InkWell(
                onTap: () => onSelect(loc),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 10),
                  child: Row(
                    children: [
                      Icon(Icons.location_on,
                          size: 18, color: Colors.grey.shade500),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              title,
                              style: AppTypography.bodySmall(context, weight: FontWeight.w600),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (subtitle.isNotEmpty)
                              Text(
                                subtitle,
                                style: AppTypography.caption(context, color: Colors.grey.shade600),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${loc.latitude.toStringAsFixed(4)},\n${loc.longitude.toStringAsFixed(4)}',
                        textAlign: TextAlign.right,
                        style: AppTypography.caption(context, color: Colors.grey.shade500),
                      ),
                    ],
                  ),
                ),
              ),
              if (!isLast)
                Divider(height: 1, color: Colors.grey.shade200),
            ],
          );
        }),
      ),
    );
  }
}

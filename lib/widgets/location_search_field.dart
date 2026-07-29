import 'dart:async';
import 'package:flutter/material.dart';
import '../services/location_search_service.dart';

class LocationSearchField extends StatefulWidget {
  final String hint;
  final TextEditingController controller;
  final void Function(LocationResult result) onLocationSelected;
  final Widget? prefixIcon;
  final InputDecoration? decoration;
  final TextStyle? style;
  final ValueChanged<String>? onSubmitted;
  final TextInputAction? textInputAction;

  const LocationSearchField({
    super.key,
    required this.hint,
    required this.controller,
    required this.onLocationSelected,
    this.prefixIcon,
    this.decoration,
    this.style,
    this.onSubmitted,
    this.textInputAction,
  });

  @override
  State<LocationSearchField> createState() => _LocationSearchFieldState();
}

class _LocationSearchFieldState extends State<LocationSearchField> {
  final LayerLink  _layerLink   = LayerLink();
  OverlayEntry?    _overlayEntry;
  Timer?           _debounce;
  List<LocationResult> _results = [];
  bool             _loading     = false;
  final Object     _tapRegionGroupId = Object();

  @override
  void dispose() {
    _debounce?.cancel();
    _removeOverlay();
    super.dispose();
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  void _showOverlay() {
    _removeOverlay();
    if (_results.isEmpty) return;

    final overlay = Overlay.of(context);
    final renderBox = context.findRenderObject() as RenderBox;
    final size = renderBox.size;

    _overlayEntry = OverlayEntry(
      builder: (ctx) => Positioned(
        width: size.width,
        child: CompositedTransformFollower(
          link:        _layerLink,
          showWhenUnlinked: false,
          offset:      Offset(0, size.height + 4),
          child: TapRegion(
            groupId: _tapRegionGroupId,
            child: Material(
              elevation:    6,
              borderRadius: BorderRadius.circular(12),
              child: ListView.separated(
                padding:     EdgeInsets.zero,
                shrinkWrap:  true,
                itemCount:   _results.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (_, i) {
                  final r = _results[i];
                  return ListTile(
                    dense:       true,
                    leading:     const Icon(Icons.location_on_outlined, size: 18),
                    title:       Text(
                      r.shortName,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                    ),
                    subtitle:    Text(
                      r.displayName,
                      maxLines:   1,
                      overflow:   TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11),
                    ),
                    onTap: () {
                      widget.controller.text = r.displayName;
                      widget.onLocationSelected(r);
                      _removeOverlay();
                      setState(() => _results = []);
                    },
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );

    overlay.insert(_overlayEntry!);
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    if (value.trim().length < 2) {
      _removeOverlay();
      setState(() { _results = []; _loading = false; });
      return;
    }

    setState(() => _loading = true);

    // 600ms debounce — respects Nominatim 1 req/sec limit
    _debounce = Timer(const Duration(milliseconds: 600), () async {
      final results = await LocationSearchService.search(value);
      if (!mounted) return;
      setState(() { _results = results; _loading = false; });
      _showOverlay();
    });
  }

  @override
  Widget build(BuildContext context) {
    final defaultDeco = widget.decoration ?? InputDecoration(
          hintText:     widget.hint,
          prefixIcon:   widget.prefixIcon ?? const Icon(Icons.search),
          border:          OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          contentPadding:  const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        );

    final resolvedDeco = defaultDeco.copyWith(
      suffixIcon: _loading
          ? const Padding(
              padding: EdgeInsets.all(12),
              child: SizedBox(
                width: 16, height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          : (widget.controller.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, size: 18),
                  onPressed: () {
                    widget.controller.clear();
                    _removeOverlay();
                    setState(() => _results = []);
                  },
                )
              : null),
    );

    return CompositedTransformTarget(
      link: _layerLink,
      child: TapRegion(
        groupId: _tapRegionGroupId,
        behavior: HitTestBehavior.translucent,
        onTapOutside: (_) => _removeOverlay(),
        child: TextField(
          controller: widget.controller,
          onChanged:  _onChanged,
          onSubmitted: widget.onSubmitted,
          textInputAction: widget.textInputAction,
          style: widget.style,
          decoration: resolvedDeco,
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:datanet/components/app_chip.dart';

class AppChipGroup extends StatefulWidget {
  final List<String> options;
  final Set<String>? initialSelected;
  final ValueChanged<Set<String>>? onChanged;
  const AppChipGroup({super.key, required this.options, this.initialSelected, this.onChanged});

  @override
  State<AppChipGroup> createState() => _AppChipGroupState();
}

class _AppChipGroupState extends State<AppChipGroup> {
  late Set<String> _selected;

  @override
  void initState() {
    super.initState();
    _selected = {...?widget.initialSelected};
  }

  void _toggle(String v) {
    setState(() {
      if (_selected.contains(v)) {
        _selected.remove(v);
      } else {
        _selected.add(v);
      }
      widget.onChanged?.call(_selected);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final v in widget.options)
          AppChip(label: v, selected: _selected.contains(v), onTap: () => _toggle(v)),
      ],
    );
  }
}

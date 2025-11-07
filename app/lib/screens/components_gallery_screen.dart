import 'package:flutter/material.dart';
import 'package:datanet/components/components.dart';
import 'package:datanet/tokens.dart';

class ComponentsGalleryScreen extends StatelessWidget {
  const ComponentsGalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Components Gallery')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _Section(title: 'Buttons'),
          _ButtonsDemo(),
          SizedBox(height: 16),
          _Section(title: 'Cards'),
          _CardsDemo(),
          SizedBox(height: 16),
          _Section(title: 'Inputs'),
          _InputsDemo(),
    SizedBox(height: 16),
    _Section(title: 'Numeric Input'),
    _NumericInputDemo(),
          SizedBox(height: 16),
          _Section(title: 'Select & Chips'),
          _SelectChipsDemo(),
          SizedBox(height: 16),
          _Section(title: 'Multi-select Chip Group'),
          _ChipGroupDemo(),
          SizedBox(height: 16),
          _Section(title: 'Slider'),
          _SliderDemo(),
          SizedBox(height: 16),
          _Section(title: 'Tooltip & Snackbar & Dialog'),
          _FeedbackDemo(),
          SizedBox(height: 16),
          _Section(title: 'Chart Legend'),
          _LegendDemo(),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  const _Section({required this.title});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Text(title, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}

class _ButtonsDemo extends StatelessWidget {
  const _ButtonsDemo();
  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: const [
        AppButton(label: 'Primary', variant: AppButtonVariant.primary),
        AppButton(label: 'Secondary', variant: AppButtonVariant.secondary),
        AppButton(label: 'Destructive', variant: AppButtonVariant.destructive),
      ],
    );
  }
}

class _CardsDemo extends StatelessWidget {
  const _CardsDemo();
  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: const [
        SizedBox(width: 260, child: AppCard(child: Text('Default Card'))),
        SizedBox(width: 260, child: AppCard(elevated: false, child: Text('Flat Card'))),
      ],
    );
  }
}

class _InputsDemo extends StatefulWidget {
  const _InputsDemo();
  @override
  State<_InputsDemo> createState() => _InputsDemoState();
}

class _InputsDemoState extends State<_InputsDemo> {
  final _c = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return SizedBox(width: 400, child: AppInput(controller: _c, placeholder: 'Placeholder'));
  }
}

class _SelectChipsDemo extends StatefulWidget {
  const _SelectChipsDemo();
  @override
  State<_SelectChipsDemo> createState() => _SelectChipsDemoState();
}

class _SelectChipsDemoState extends State<_SelectChipsDemo> {
  String? _val = 'One';
  bool _chip = false;
  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      children: [
        SizedBox(
          width: 240,
          child: AppSelect<String>(
            value: _val,
            items: const [
              DropdownMenuItem(value: 'One', child: Text('One')),
              DropdownMenuItem(value: 'Two', child: Text('Two')),
            ],
            onChanged: (v) => setState(() => _val = v),
          ),
        ),
        AppChip(label: 'Chip', selected: _chip, onTap: () => setState(() => _chip = !_chip)),
      ],
    );
  }
}

class _SliderDemo extends StatefulWidget {
  const _SliderDemo();
  @override
  State<_SliderDemo> createState() => _SliderDemoState();
}

class _SliderDemoState extends State<_SliderDemo> {
  double _v = 50;
  @override
  Widget build(BuildContext context) {
    return SizedBox(width: 300, child: AppSlider(value: _v, min: 0, max: 100, divisions: 10, onChanged: (v) => setState(() => _v = v)));
  }
}

class _FeedbackDemo extends StatelessWidget {
  const _FeedbackDemo();
  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      children: [
        AppTooltip(message: 'Tooltip message', child: const Icon(Icons.info_outline)),
        AppButton(label: 'Snackbar', onPressed: () => AppSnackbar.show(context, 'Hello')),
        AppButton(label: 'Dialog', onPressed: () => AppDialog.show(context, title: 'Title', child: const Text('Body'), actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Close'))
        ])),
      ],
    );
  }
}

class _LegendDemo extends StatefulWidget {
  const _LegendDemo();
  @override
  State<_LegendDemo> createState() => _LegendDemoState();
}

class _LegendDemoState extends State<_LegendDemo> {
  final Set<int> _hidden = {2}; // start third series hidden as before

  @override
  Widget build(BuildContext context) {
    final chartExt = Theme.of(context).extension<ChartTokens>();
    final fallback = const [Colors.blue, Colors.teal, Colors.green, Colors.orange, Colors.purple];
    final base = (chartExt?.categorical ?? const <Color>[]);
    // Build a working palette ensuring at least 3 colors by padding with fallback.
    final List<Color> palette = List<Color>.from(base);
    var i = 0;
    while (palette.length < 3 && i < fallback.length) {
      // Avoid duplicating an existing color if possible.
      final c = fallback[i];
      if (!palette.contains(c)) palette.add(c);
      i++;
    }
    if (palette.isEmpty) {
      palette.addAll(fallback.take(3));
    }
    // Limit demo to first 5 colors for readability.
    final display = palette.take(5).toList();
    final items = List.generate(display.length, (index) => AppChartLegendItem(
          label: 'Series ${String.fromCharCode(65 + index)}',
          color: display[index],
          visible: !_hidden.contains(index),
        ));
    return AppChartLegend(
      items: items,
      onToggleVisibility: (idx) => setState(() {
        if (_hidden.contains(idx)) {
          _hidden.remove(idx);
        } else {
          _hidden.add(idx);
        }
      }),
    );
  }
}

class _NumericInputDemo extends StatefulWidget {
  @override
  State<_NumericInputDemo> createState() => _NumericInputDemoState();
}

class _ChipGroupDemo extends StatefulWidget {
  @override
  State<_ChipGroupDemo> createState() => _ChipGroupDemoState();
}

class _ChipGroupDemoState extends State<_ChipGroupDemo> {
  Set<String> _selected = {'US'};
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppChipGroup(
          options: const ['US', 'CA', 'DE', 'FR'],
          initialSelected: _selected,
          onChanged: (s) => setState(() => _selected = s),
        ),
        const SizedBox(height: 8),
        Text('Selected: ${_selected.join(', ')}'),
      ],
    );
  }
}

class _NumericInputDemoState extends State<_NumericInputDemo> {
  double _value = 10;
  @override
  Widget build(BuildContext context) {
    return AppNumericInput(
      initialValue: _value,
      min: 0,
      max: 100,
      step: 5,
      onChanged: (v) => setState(() => _value = v),
    );
  }
}

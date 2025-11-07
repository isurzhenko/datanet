import 'package:flutter/material.dart';
import 'package:datanet/components/app_input.dart';

class AppNumericInput extends StatefulWidget {
  final double? initialValue;
  final double? min;
  final double? max;
  final double step;
  final ValueChanged<double>? onChanged;

  const AppNumericInput({super.key, this.initialValue, this.min, this.max, this.step = 1, this.onChanged});

  @override
  State<AppNumericInput> createState() => _AppNumericInputState();
}

class _AppNumericInputState extends State<AppNumericInput> {
  late TextEditingController _c;
  @override
  void initState() {
    super.initState();
    _c = TextEditingController(text: widget.initialValue?.toString() ?? '');
  }

  void _commit(String v) {
    final parsed = double.tryParse(v);
    if (parsed == null) return;
    if (widget.min != null && parsed < widget.min!) return;
    if (widget.max != null && parsed > widget.max!) return;
    widget.onChanged?.call(parsed);
  }

  void _inc() {
    final current = double.tryParse(_c.text) ?? 0;
    var next = current + widget.step;
    if (widget.max != null && next > widget.max!) next = widget.max!;
    _c.text = next.toString();
    _commit(_c.text);
  }

  void _dec() {
    final current = double.tryParse(_c.text) ?? 0;
    var next = current - widget.step;
    if (widget.min != null && next < widget.min!) next = widget.min!;
    _c.text = next.toString();
    _commit(_c.text);
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(width: 140, child: AppInput(controller: _c, keyboardType: TextInputType.number, onSubmitted: _commit)),
        IconButton(onPressed: _dec, icon: const Icon(Icons.remove)),
        IconButton(onPressed: _inc, icon: const Icon(Icons.add)),
      ],
    );
  }
}

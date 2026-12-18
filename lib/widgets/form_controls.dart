// Form controls used by the generated pages. They remember their own value.
import 'package:flutter/material.dart';

class AbCheckbox extends StatefulWidget {
  const AbCheckbox({super.key, required this.label, this.initial = false, this.onChanged});

  final String label;
  final bool initial;
  final ValueChanged<bool>? onChanged;

  @override
  State<AbCheckbox> createState() => _AbCheckboxState();
}

class _AbCheckboxState extends State<AbCheckbox> {
  late bool value = widget.initial;

  @override
  void initState() {
    super.initState();
    widget.onChanged?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    return CheckboxListTile(
      contentPadding: EdgeInsets.zero,
      controlAffinity: ListTileControlAffinity.leading,
      title: Text(widget.label),
      value: value,
      onChanged: (v) {
        setState(() => value = v ?? false);
        widget.onChanged?.call(value);
      },
    );
  }
}

class AbSwitch extends StatefulWidget {
  const AbSwitch({super.key, required this.label, this.initial = false, this.onChanged});

  final String label;
  final bool initial;
  final ValueChanged<bool>? onChanged;

  @override
  State<AbSwitch> createState() => _AbSwitchState();
}

class _AbSwitchState extends State<AbSwitch> {
  late bool value = widget.initial;

  @override
  void initState() {
    super.initState();
    widget.onChanged?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(widget.label),
      value: value,
      onChanged: (v) {
        setState(() => value = v);
        widget.onChanged?.call(v);
      },
    );
  }
}

class AbDropdown extends StatefulWidget {
  const AbDropdown({super.key, required this.label, required this.options, this.onChanged});

  final String label;
  final List<String> options;
  final ValueChanged<String?>? onChanged;

  @override
  State<AbDropdown> createState() => _AbDropdownState();
}

class _AbDropdownState extends State<AbDropdown> {
  @override
  void initState() {
    super.initState();
    widget.onChanged?.call(widget.options.isEmpty ? null : widget.options.first);
  }

  @override
  Widget build(BuildContext context) {
    return DropdownMenu<String>(
      label: Text(widget.label),
      initialSelection: widget.options.isEmpty ? null : widget.options.first,
      expandedInsets: EdgeInsets.zero,
      onSelected: widget.onChanged,
      dropdownMenuEntries: [for (final o in widget.options) DropdownMenuEntry(value: o, label: o)],
    );
  }
}

import 'package:flutter/material.dart';

import 'backend.dart';

/// Loads rows once and builds [itemBuilder] for each, with loading, error and empty states.
class DataList extends StatefulWidget {
  const DataList({super.key, required this.load, required this.itemBuilder, this.emptyText = 'Nothing here yet.', this.filter, this.listen});

  final Future<List<Map<String, dynamic>>> Function() load;
  final Widget Function(BuildContext context, Map<String, dynamic> item) itemBuilder;
  final String emptyText;

  /// Keeps only rows that pass (search box, dropdown or filter chips on the page).
  final bool Function(Map<String, dynamic> row)? filter;

  /// Re-filters when this changes (the page's form fields).
  final Listenable? listen;

  @override
  State<DataList> createState() => _DataListState();
}

class _DataListState extends State<DataList> {
  late Future<List<Map<String, dynamic>>> future = widget.load();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: future,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()));
        }
        if (snap.hasError) {
          return Column(
            children: [
              Text(friendlyError(snap.error!), textAlign: TextAlign.center),
              TextButton(onPressed: () => setState(() => future = widget.load()), child: const Text('Try again')),
            ],
          );
        }
        final all = snap.data ?? const <Map<String, dynamic>>[];
        if (all.isEmpty) {
          return Padding(padding: const EdgeInsets.all(16), child: Text(widget.emptyText, textAlign: TextAlign.center));
        }
        Widget list(BuildContext context) {
          final rows = widget.filter == null ? all : all.where(widget.filter!).toList();
          if (rows.isEmpty) {
            return const Padding(padding: EdgeInsets.all(16), child: Text('No matches. Try another search or filter.', textAlign: TextAlign.center));
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [for (final row in rows) widget.itemBuilder(context, row)],
          );
        }

        final listen = widget.listen;
        return listen == null ? list(context) : ListenableBuilder(listenable: listen, builder: (context, _) => list(context));
      },
    );
  }
}

/// Shows one number worked out from rows: a sum, a count or an average.
/// Used for totals such as "Spent this month".
class DataTotal extends StatefulWidget {
  const DataTotal({
    super.key,
    required this.load,
    this.field = '',
    this.calc = 'sum',
    this.groupBy = '',
    this.prefix = '',
    this.suffix = '',
    this.label = '',
    this.size = 28,
    this.alignEnd = false,
    this.color,
    this.filter,
    this.listen,
  });

  final Future<List<Map<String, dynamic>>> Function() load;
  final String field;
  /// sum, count, average (per row) or perGroup (sum ÷ number of different [groupBy] values, e.g. per month).
  final String calc;
  final String groupBy;
  final String prefix;
  final String suffix;
  final String label;
  final double size;
  final bool alignEnd;
  final Color? color;
  final bool Function(Map<String, dynamic> row)? filter;
  final Listenable? listen;

  @override
  State<DataTotal> createState() => _DataTotalState();
}

class _DataTotalState extends State<DataTotal> {
  late Future<List<Map<String, dynamic>>> future = widget.load();

  double _number(Map<String, dynamic> row) =>
      double.tryParse(fill(row, '{{${widget.field}}}').replaceAll(RegExp(r'[^0-9.-]'), '')) ?? 0;

  String _work(List<Map<String, dynamic>> all) {
    final rows = widget.filter == null ? all : all.where(widget.filter!).toList();
    double v;
    switch (widget.calc) {
      case 'count':
        return '${widget.prefix}${rows.length}${widget.suffix}';
      case 'average':
        v = rows.isEmpty ? 0 : rows.map(_number).fold(0.0, (a, b) => a + b) / rows.length;
      case 'perGroup':
        final groups = rows.map((r) => fill(r, '{{${widget.groupBy}}}')).toSet();
        v = groups.isEmpty ? 0 : rows.map(_number).fold(0.0, (a, b) => a + b) / groups.length;
      default:
        v = rows.map(_number).fold(0.0, (a, b) => a + b);
    }
    return '${widget.prefix}${formatAmount(v)}${widget.suffix}';
  }

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(fontSize: widget.size, fontWeight: FontWeight.w800, color: widget.color);
    Widget show(String text) => Column(
          crossAxisAlignment: widget.alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.label.isNotEmpty) Text(widget.label, style: TextStyle(fontSize: 13, color: widget.color?.withValues(alpha: 0.8))),
            Text(text, style: style),
          ],
        );
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: future,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) return show('…');
        if (snap.hasError) {
          return InkWell(onTap: () => setState(() => future = widget.load()), child: show('— (tap to retry)'));
        }
        final rows = snap.data ?? const <Map<String, dynamic>>[];
        final listen = widget.listen;
        return listen == null ? show(_work(rows)) : ListenableBuilder(listenable: listen, builder: (context, _) => show(_work(rows)));
      },
    );
  }
}

/// 1234567.5 → "12,34,567.50" (Indian grouping); whole numbers without decimals.
String formatAmount(double v) {
  final negative = v < 0;
  final parts = v.abs().toStringAsFixed(v == v.roundToDouble() ? 0 : 2).split('.');
  var whole = parts[0];
  if (whole.length > 3) {
    final last3 = whole.substring(whole.length - 3);
    var rest = whole.substring(0, whole.length - 3);
    final groups = <String>[];
    while (rest.length > 2) {
      groups.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) groups.insert(0, rest);
    whole = '${groups.join(',')},$last3';
  }
  return '${negative ? '-' : ''}$whole${parts.length > 1 ? '.${parts[1]}' : ''}';
}

/// True if [row] matches every search text / filter value in [queries].
/// Looks in the row fields named in [keys] (all fields when empty).
/// Empty values, and values starting with "All" (e.g. "All categories"), match everything.
bool rowMatches(Map<String, dynamic> row, List<String> queries, List<String> keys) {
  final parts = keys.isEmpty ? row.values.map((v) => v?.toString() ?? '') : keys.map((k) => fill(row, '{{$k}}'));
  final haystack = parts.join(' ').toLowerCase();
  for (final q in queries) {
    final t = q.trim().toLowerCase();
    if (t.isEmpty || t == 'all' || t.startsWith('all ')) continue;
    if (!haystack.contains(t)) return false;
  }
  return true;
}

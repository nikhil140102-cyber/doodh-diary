import 'package:flutter/material.dart';

import '../backend/backend.dart';
import '../backend/data_list.dart';
import '../backend/page_actions.dart';
import '../widgets/form_controls.dart';

class MilkLogPage extends StatefulWidget {
  const MilkLogPage({super.key});

  @override
  State<MilkLogPage> createState() => _MilkLogPageState();
}

class _MilkLogPageState extends State<MilkLogPage> with PageActions {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF4F8FE),
      appBar: AppBar(title: Text('Doodh Diary'), backgroundColor: Color(0xFFF4F8FE)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              AbDropdown(label: 'Month', options: const ['Dec 2026', 'Jan 2027', 'Feb 2027', 'Nov 2026'], onChanged: (v) => setValue('month', v)),
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(color: Color(0xFF1F6FEB), borderRadius: BorderRadius.circular(20), boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 4, offset: Offset(0, 1))]),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 8,
                  children: [
                    DataTotal(
                      load: () => Backend.list('expenses', limit: 1000),
                      label: 'Bill this month',
                      field: 'amount',
                      calc: 'sum',
                      groupBy: 'month',
                      prefix: '₹',
                      suffix: '',
                      size: 34,
                      color: Color(0xFFFFFFFF),
                      listen: changes,
                      filter: (row) => rowMatches(row, [value('month')], const ['month']),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      spacing: 8,
                      children: [
                        Expanded(child: DataTotal(
                          load: () => Backend.list('expenses', limit: 1000),
                          label: 'Milk received',
                          field: 'litres',
                          calc: 'sum',
                          groupBy: 'month',
                          prefix: '',
                          suffix: ' L',
                          size: 18,
                          color: Color(0xFFFFFFFF),
                          listen: changes,
                          filter: (row) => rowMatches(row, [value('month')], const ['month']),
                        )),
                        Expanded(child: DataTotal(
                          load: () => Backend.list('expenses', limit: 1000),
                          label: 'Days received',
                          field: 'litres',
                          calc: 'count',
                          groupBy: 'month',
                          prefix: '',
                          suffix: '',
                          size: 18,
                          color: Color(0xFFFFFFFF),
                          listen: changes,
                          filter: (row) => rowMatches(row, [value('month')], const ['month']),
                        )),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(width: double.infinity, child: ElevatedButton(onPressed: () => Navigator.pushNamed(context, '/milkreceived', arguments: ModalRoute.of(context)?.settings.arguments), style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF1F6FEB), foregroundColor: Color(0xFFFFFFFF), padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))), child: Text('✓ Milk received'))),
              Text('Daily log', textAlign: TextAlign.left, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Color(0xFF1B1B1B))),
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(color: Color(0xFFFFFFFF), borderRadius: BorderRadius.circular(16), boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 4, offset: Offset(0, 1))]),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 8,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      spacing: 6,
                      children: [
                        Expanded(child: Text('Date', textAlign: TextAlign.left, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF1B1B1B)))),
                        Expanded(child: Text('Milk', textAlign: TextAlign.left, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF1B1B1B)))),
                        Expanded(child: Text('Amount', textAlign: TextAlign.right, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF1B1B1B)))),
                      ],
                    ),
                    Divider(color: Color(0xFFE2E2E2), thickness: 1, height: 16),
                    DataList(
                      load: () => Backend.list('milk_log', limit: 500),
                      emptyText: 'No milk logged yet. Tap “✓ Milk received”.',
                      listen: changes,
                      filter: (row) => rowMatches(row, [value('month')], const ['month']),
                      itemBuilder: (context, item) => Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 8,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            spacing: 6,
                            children: [
                              Expanded(child: Text(fill(item, '{{day}} {{month}}'), textAlign: TextAlign.left, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF1B1B1B)))),
                              Expanded(child: Text(fill(item, '{{litres}} L'), textAlign: TextAlign.left, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: Color(0xFF1B1B1B)))),
                              Expanded(child: Text(fill(item, '₹{{amount}}'), textAlign: TextAlign.right, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF1B1B1B)))),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

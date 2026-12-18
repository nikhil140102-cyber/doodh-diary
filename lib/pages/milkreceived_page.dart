import 'package:flutter/material.dart';

import '../backend/backend.dart';
import '../backend/page_actions.dart';
import '../widgets/form_controls.dart';

class MilkReceivedPage extends StatefulWidget {
  const MilkReceivedPage({super.key});

  @override
  State<MilkReceivedPage> createState() => _MilkReceivedPageState();
}

class _MilkReceivedPageState extends State<MilkReceivedPage> with PageActions {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFFFFFF),
      appBar: AppBar(title: Text('Milk received'), backgroundColor: Color(0xFFFFFFFF)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              AbDropdown(label: 'Date', options: const ['1', '2', '3', '4', '5', '6', '7', '8', '9', '10', '11', '12', '13', '14', '15', '16', '17', '18', '19', '20', '21', '22', '23', '24', '25', '26', '27', '28', '29', '30', '31'], onChanged: (v) => setValue('day', v)),
              AbDropdown(label: 'Month', options: const ['Dec 2026', 'Jan 2027', 'Feb 2027', 'Nov 2026'], onChanged: (v) => setValue('month', v)),
              AbDropdown(label: 'Milk received (litres)', options: const ['0.5', '1', '1.5', '2', '2.5', '3'], onChanged: (v) => setValue('litres', v)),
              TextField(controller: field('amount'), keyboardType: TextInputType.number, decoration: InputDecoration(labelText: 'Amount (₹)', hintText: '60 per litre, so 1 L = 60', border: const OutlineInputBorder())),
              SizedBox(width: double.infinity, child: ElevatedButton(onPressed: () => run(() => Backend.insert('milk_log', collect()), message: 'Milk saved', goTo: '/'), style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF1F6FEB), foregroundColor: Color(0xFFFFFFFF), padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))), child: Text('✓ Save'))),
              SizedBox(width: double.infinity, child: ElevatedButton(onPressed: () => Navigator.maybePop(context), style: ElevatedButton.styleFrom(backgroundColor: Color(0xFFFFFFFF), foregroundColor: Color(0xFF1B1B1B), padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))), child: Text('Cancel'))),
            ],
          ),
        ),
      ),
    );
  }
}

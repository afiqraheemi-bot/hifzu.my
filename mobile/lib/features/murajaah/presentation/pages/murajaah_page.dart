import 'package:flutter/material.dart';
import 'package:hifzu_mobile/features/bank_hafazan/presentation/pages/bank_hafazan_page.dart';

class MurajaahPage extends StatelessWidget {
  const MurajaahPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Murajaah')),
      body: const BankHafazanContent(),
    );
  }
}

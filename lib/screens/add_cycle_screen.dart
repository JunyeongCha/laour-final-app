// lib/screens/add_cycle_screen.dart
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:laour_final_app/models/cycle.dart';

class AddCycleScreen extends StatefulWidget {
  const AddCycleScreen({super.key});

  @override
  State<AddCycleScreen> createState() => _AddCycleScreenState();
}

class _AddCycleScreenState extends State<AddCycleScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _tickerController = TextEditingController();
  final _amountController = TextEditingController();
  final _divisionsController = TextEditingController(text: '40');
  final _profitTargetController = TextEditingController(text: '10');

  @override
  void dispose() {
    _nameController.dispose();
    _tickerController.dispose();
    _amountController.dispose();
    _divisionsController.dispose();
    _profitTargetController.dispose();
    super.dispose();
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final newCycle = Cycle()
        ..id = DateTime.now().millisecondsSinceEpoch.toString()
        ..name = _nameController.text
        ..ticker = _tickerController.text.toUpperCase()
        ..totalInvestmentAmount = double.parse(_amountController.text)
        ..divisionCount = int.parse(_divisionsController.text)
        ..targetProfitPercentage = double.parse(_profitTargetController.text)
        ..status = 'inProgress'
        ..createdAt = DateTime.now()
        ..tradeRecords = HiveList(Hive.box<TradeRecord>('trade_records'));

      Hive.box<Cycle>('cycles').add(newCycle);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('새 사이클 추가')),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: '사이클 이름 (예: TQQQ 첫번째)'),
                validator: (value) => (value == null || value.isEmpty) ? '이름을 입력해주세요.' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _tickerController,
                decoration: const InputDecoration(labelText: '종목 티커 (예: TQQQ)'),
                textCapitalization: TextCapitalization.characters,
                validator: (value) => (value == null || value.isEmpty) ? '티커를 입력해주세요.' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(
                  labelText: '총 투자금',
                  suffixText: '원', // [핵심 수정] '원' 단위를 명확히 표시
                ),
                keyboardType: TextInputType.number,
                validator: (value) => (value == null || double.tryParse(value) == null) ? '숫자만 입력해주세요.' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _divisionsController,
                decoration: const InputDecoration(labelText: '분할 횟수'),
                keyboardType: TextInputType.number,
                validator: (value) => (value == null || int.tryParse(value) == null) ? '정수만 입력해주세요.' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _profitTargetController,
                decoration: const InputDecoration(labelText: '목표 수익률 (%)'),
                keyboardType: TextInputType.number,
                validator: (value) => (value == null || double.tryParse(value) == null) ? '숫자만 입력해주세요.' : null,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                onPressed: _submitForm,
                child: const Text('사이클 생성하기'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
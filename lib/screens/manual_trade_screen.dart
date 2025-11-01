// lib/screens/manual_trade_screen.dart
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:laour_final_app/models/cycle.dart';

// 거래 종류를 명확히 하기 위한 Enum (UI에서 사용)
enum ManualTradeType { manualBuy, manualSell }

class ManualTradeScreen extends StatefulWidget {
  final Cycle cycle;
  final double? prefilledPrice;
  final double? prefilledQuantity;

  const ManualTradeScreen({
    super.key,
    required this.cycle,
    this.prefilledPrice,
    this.prefilledQuantity,
  });

  @override
  State<ManualTradeScreen> createState() => _ManualTradeScreenState();
}

class _ManualTradeScreenState extends State<ManualTradeScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _priceController;
  late TextEditingController _quantityController;
  ManualTradeType _selectedTradeType = ManualTradeType.manualBuy;

  @override
  void initState() {
    super.initState();
    _priceController = TextEditingController(text: widget.prefilledPrice?.toString() ?? '');
    _quantityController = TextEditingController(text: widget.prefilledQuantity?.toString() ?? '');
  }

  @override
  void dispose() {
    _priceController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      final tradeRecordBox = Hive.box<TradeRecord>('trade_records');
      final newRecord = TradeRecord()
        ..id = DateTime.now().millisecondsSinceEpoch.toString()
        ..type = _selectedTradeType == ManualTradeType.manualBuy ? 'manualBuy' : 'manualSell'
        ..price = double.parse(_priceController.text)
        ..quantity = double.parse(_quantityController.text)
        ..timestamp = DateTime.now()
        ..isPlanned = false;

      await tradeRecordBox.add(newRecord);
      widget.cycle.tradeRecords.add(newRecord);
      await widget.cycle.save();

      if (mounted) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('수동 거래 추가')),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('거래 종류', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              Row(
                children: [
                  Expanded(
                    child: RadioListTile<ManualTradeType>(
                      title: const Text('수동 매수'),
                      value: ManualTradeType.manualBuy,
                      groupValue: _selectedTradeType,
                      onChanged: (value) => setState(() => _selectedTradeType = value!),
                    ),
                  ),
                  Expanded(
                    child: RadioListTile<ManualTradeType>(
                      title: const Text('수동 매도'),
                      value: ManualTradeType.manualSell,
                      groupValue: _selectedTradeType,
                      onChanged: (value) => setState(() => _selectedTradeType = value!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _priceController,
                decoration: const InputDecoration(labelText: '체결 가격'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (value) => (value == null || double.tryParse(value) == null) ? '숫자만 입력해주세요.' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _quantityController,
                decoration: const InputDecoration(labelText: '수량'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (value) => (value == null || double.tryParse(value) == null) ? '숫자만 입력해주세요.' : null,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _submitForm,
                child: const Text('거래 기록 저장하기'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
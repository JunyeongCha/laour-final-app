// lib/screens/trade_result_screen.dart
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';
import 'package:laour_final_app/models/cycle.dart';
import 'package:laour_final_app/models/order_guide.dart';
import 'package:laour_final_app/screens/manual_trade_screen.dart';

class TradeResultScreen extends StatefulWidget {
  final Cycle cycle;
  final OrderGuide guide;

  const TradeResultScreen({super.key, required this.cycle, required this.guide});

  @override
  State<TradeResultScreen> createState() => _TradeResultScreenState();
}

class _TradeResultScreenState extends State<TradeResultScreen> {
  bool _showDetailedOptions = false;

  void _onResultSelected(bool wasExecuted) async {
    if (wasExecuted) {
      if (widget.guide.price == null || widget.guide.quantity == null) return;

      final tradeRecordBox = Hive.box<TradeRecord>('trade_records');
      final newRecord = TradeRecord()
        ..id = DateTime.now().millisecondsSinceEpoch.toString()
        ..type = 'locBuy'
        ..price = widget.guide.price!
        ..quantity = widget.guide.quantity!
        ..timestamp = DateTime.now()
        ..isPlanned = true;

      await tradeRecordBox.add(newRecord);
      widget.cycle.tradeRecords.add(newRecord);
      await widget.cycle.save();
      
      if (mounted) Navigator.of(context).pop();
    } else {
      setState(() {
        _showDetailedOptions = true;
      });
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('${widget.cycle.name} 결과 입력')),
      body: _showDetailedOptions ? _buildDetailedOptions() : _buildInitialQuestion(),
    );
  }

  Widget _buildInitialQuestion() {
    final guide = widget.guide;
    final dateString = DateFormat('MM/dd(E)', 'ko_KR').format(guide.date);
    
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '$dateString 종가 기준\n\$${guide.price?.toStringAsFixed(2) ?? '?'}에 ${guide.quantity?.toStringAsFixed(2) ?? '?'}주 매수 주문이\n체결되었습니까?',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, height: 1.5),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 48),
          ElevatedButton(
            onPressed: () => _onResultSelected(true),
            child: const Text('예, 정확히 체결되었습니다'),
          ),
          OutlinedButton(
            onPressed: () => _onResultSelected(false),
            child: const Text('아니요, 문제가 있습니다'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailedOptions() {
    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        ListTile(
          title: const Text('주문을 넣었지만 체결되지 않음'),
          subtitle: const Text('가장 일반적인 "미체결" 상황입니다.'),
          onTap: () => Navigator.of(context).pop(),
        ),
        ListTile(
          title: const Text('주문을 넣는 것을 잊음'),
          subtitle: const Text('마찬가지로 아무것도 기록되지 않습니다.'),
          onTap: () => Navigator.of(context).pop(),
        ),
        ListTile(
          title: const Text('다른 가격 / 수량으로 체결됨'),
          subtitle: const Text('실제 체결된 정보를 직접 입력합니다.'),
          onTap: () async {
            // 현재 화면을 닫고, 수동 거래 화면에서 돌아올 때까지 기다립니다.
            Navigator.of(context).pop();
            await Navigator.of(context).push(MaterialPageRoute(
              builder: (context) => ManualTradeScreen(
                cycle: widget.cycle,
                prefilledPrice: widget.guide.price,
                prefilledQuantity: widget.guide.quantity,
              ),
            ));
          },
        ),
      ],
    );
  }
}
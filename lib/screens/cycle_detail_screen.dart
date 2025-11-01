// lib/screens/cycle_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:laour_final_app/models/cycle.dart';
import 'package:laour_final_app/models/order_guide.dart';
import 'package:laour_final_app/screens/manual_trade_screen.dart';
import 'package:laour_final_app/screens/trade_result_screen.dart';
import 'package:laour_final_app/services/calculation_service.dart';

// 화면 자동 새로고침을 위해 StatefulWidget으로 변경
class CycleDetailScreen extends StatefulWidget {
  final Cycle cycle;
  const CycleDetailScreen({super.key, required this.cycle});

  @override
  State<CycleDetailScreen> createState() => _CycleDetailScreenState();
}

class _CycleDetailScreenState extends State<CycleDetailScreen> {
  final CalculationService _calculationService = CalculationService();
  late PortfolioState _portfolioState;
  late OrderGuide _orderGuide;

  @override
  void initState() {
    super.initState();
    _recalculateState(); // 위젯이 처음 생성될 때 상태를 계산합니다.
  }
  
  // 상태를 다시 계산하고 화면을 새로고침하는 메소드
  void _recalculateState() {
    // TODO: 실제 주가 API 연동 필요
    const double currentPrice = 60.0;
    const double lastClosePrice = 58.0;

    // setState() 안에서 계산을 호출하여, 계산이 끝나면 화면이 다시 그려지도록 합니다.
    setState(() {
      _portfolioState = _calculationService.calculatePortfolio(widget.cycle, currentPrice);
      _orderGuide = _calculationService.determineOrderGuide(widget.cycle, _portfolioState, lastClosePrice);
    });
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(locale: 'ko_KR', symbol: '₩');
    
    return Scaffold(
      appBar: AppBar(title: Text(widget.cycle.name)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. 오늘의 미션 브리핑 카드
            _buildMissionCard(context, _orderGuide),
            const SizedBox(height: 24),
            
            // 2. 오늘의 할 일 체크리스트
            Text("✅ 오늘의 할 일", style: Theme.of(context).textTheme.titleLarge),
            const Divider(height: 16),
            ListTile(
              title: const Text("어제 주문 결과 입력하기"),
              subtitle: Text(DateFormat('MM/dd(E)', 'ko_KR').format(_orderGuide.date) + ' 주문 결과'),
              leading: const Icon(Icons.edit_calendar_outlined),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () async {
                await Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => TradeResultScreen(
                      cycle: widget.cycle,
                      guide: _orderGuide,
                    ),
                  ),
                );
                // 결과 입력 화면에서 돌아온 후, 화면을 즉시 새로고침합니다.
                _recalculateState();
              },
            ),
            CheckboxListTile(
              title: const Text("오늘 주문 등록하기"),
              value: false, // TODO: 실제 완료 여부 상태와 연결 필요
              onChanged: (value) {},
            ),
            const SizedBox(height: 24),

            // 3. 실시간 현황판
            Text("📊 실시간 현황판", style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            _buildInfoTile('평균 매수 단가', '\$${_portfolioState.averageBuyPrice.toStringAsFixed(2)}'),
            _buildInfoTile('총 매수 금액', currencyFormat.format(_portfolioState.totalBuyAmount)),
            _buildInfoTile(
              '현재 수익률', 
              '${_portfolioState.currentProfitRate.toStringAsFixed(2)}%',
              valueColor: _portfolioState.currentProfitRate >= 0 ? Colors.green : Colors.red,
            ),
            _buildInfoTile('매도 목표가', '\$${_portfolioState.sellTargetPrice.toStringAsFixed(2)}'),
            const SizedBox(height: 8),
            Text(
              "진행 현황 (${_portfolioState.plannedTradeCount} / ${widget.cycle.divisionCount}회)",
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            LinearProgressIndicator(
              value: (_portfolioState.plannedTradeCount / widget.cycle.divisionCount).clamp(0.0, 1.0),
              minHeight: 10,
              borderRadius: BorderRadius.circular(5),
            ),
            const SizedBox(height: 24),

            // 4. 기타 기능 버튼들
            Wrap(
              spacing: 8.0,
              alignment: WrapAlignment.center,
              children: [
                ElevatedButton.icon(
                  icon: const Icon(Icons.add_shopping_cart),
                  label: const Text('수동 거래 추가'),
                  onPressed: () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => ManualTradeScreen(cycle: widget.cycle),
                      ),
                    );
                    _recalculateState(); // 수동 거래 입력 후에도 화면 새로고침
                  },
                ),
                ElevatedButton.icon(
                  icon: const Icon(Icons.warning_amber_rounded),
                  label: const Text('위기 관리 가이드'),
                  onPressed: () {
                    // TODO: 위기 관리 가이드 팝업 기능 구현
                  },
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  // [생략 없앤 부분 1] 오늘의 미션 카드를 만드는 헬퍼 위젯
  Widget _buildMissionCard(BuildContext context, OrderGuide guide) {
    // 목표 수익률 달성 시 보여줄 특별한 UI
    if (guide.action == OrderActionType.marketSell) {
      return Card(
        color: Colors.red.shade700,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Text(
                "🚨 당장 다 팔아버려!",
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                guide.message,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.white),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  // TODO: 7단계에서 '수익금 정산' 로직과 연결
                }, 
                child: const Text('판매 완료 확인'),
              )
            ],
          ),
        ),
      );
    }

    // 일반적인 상황에서 보여줄 미션 카드
    return Card(
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "🎯 오늘의 미션",
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Theme.of(context).colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              guide.message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onPrimaryContainer,
              ),
            ),
            if (guide.action == OrderActionType.locBuy && guide.price != null && guide.quantity != null)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text(
                  "${guide.ticker}: \$${guide.price!.toStringAsFixed(2)}에 ${guide.quantity!.toStringAsFixed(2)}주 매수",
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // [생략 없앤 부분 2] 현황판의 각 항목을 만드는 헬퍼 위젯
  Widget _buildInfoTile(String title, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: TextStyle(fontSize: 16, color: Colors.grey.shade700)),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}
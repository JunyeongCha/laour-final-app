// lib/screens/cycle_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // 숫자 포맷팅을 위해 임포트
import 'package:laour_final_app/models/cycle.dart';

class CycleDetailScreen extends StatelessWidget {
  // 이전 화면(홈 화면)에서 어떤 사이클을 보여줄지 전달받기 위한 변수입니다.
  final Cycle cycle;

  const CycleDetailScreen({super.key, required this.cycle});

  @override
  Widget build(BuildContext context) {
    // 숫자를 원화(₩) 형식으로 예쁘게 보여주기 위한 포맷터입니다.
    final currencyFormat = NumberFormat.currency(locale: 'ko_KR', symbol: '₩');

    return Scaffold(
      appBar: AppBar(
        // 앱 바의 제목을 전달받은 사이클의 이름으로 설정합니다.
        title: Text(cycle.name),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // TODO: 5단계에서 '오늘의 할 일 체크리스트'가 여기에 추가될 예정입니다.
            const Text("체크리스트 (구현 예정)"),
            const Divider(height: 32),

            // TODO: 5단계에서 '실시간 현황판'이 여기에 추가될 예정입니다.
            Text(
              "📊 실시간 현황판 (계산 로직 구현 예정)",
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            _buildInfoTile('평균 매수 단가', '계산 중...'),
            _buildInfoTile('현재 수익률', '계산 중...'),
            const Divider(height: 32),
            
            // 이번 단계에서 구현하고 테스트할 '기본 정보' 섹션입니다.
            Text(
              "ℹ️ 사이클 기본 정보",
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            _buildInfoTile('종목 티커', cycle.ticker),
            _buildInfoTile('총 투자금', currencyFormat.format(cycle.totalInvestmentAmount)),
            _buildInfoTile('분할 횟수', '${cycle.divisionCount}회'),
            _buildInfoTile('목표 수익률', '${cycle.targetProfitPercentage}%'),

            // TODO: 6단계에서 '수동 거래' 및 '위기 관리' 버튼이 여기에 추가될 예정입니다.
          ],
        ),
      ),
    );
  }

  // 정보 타일을 예쁘게 만드는 헬퍼 위젯입니다.
  Widget _buildInfoTile(String title, String value) {
    return ListTile(
      title: Text(title, style: const TextStyle(color: Colors.grey)),
      trailing: Text(
        value,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    );
  }
}
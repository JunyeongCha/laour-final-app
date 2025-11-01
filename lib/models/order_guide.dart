// lib/models/order_guide.dart
enum OrderActionType {
  locBuy,      // 지정가(LOC) 매수하기
  marketSell,  // 시장가로 전량 매도하기
  hold,        // 아무것도 하지 않고 관망하기
  addFunds,    // 자금 추가하기 (리밸런싱)
}

class OrderGuide {
  final OrderActionType action;
  final String ticker;
  final String message;
  final double? price;
  final double? quantity;
  final DateTime date; // 이 미션이 어떤 날짜 기준인지 명시

  OrderGuide({
    required this.action,
    required this.ticker,
    required this.message,
    required this.date,
    this.price,
    this.quantity,
  });
}
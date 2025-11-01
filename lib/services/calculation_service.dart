// lib/services/calculation_service.dart
import 'package:flutter/material.dart';
import 'package:laour_final_app/models/cycle.dart';
import 'package:laour_final_app/models/order_guide.dart';

class PortfolioState {
  final double averageBuyPrice;
  final double totalBuyAmount; // 이 값은 이제 '원화' 기준입니다.
  final double totalQuantity;
  final int plannedTradeCount;
  final double currentProfitRate;
  final double sellTargetPrice;

  PortfolioState({
    this.averageBuyPrice = 0.0,
    this.totalBuyAmount = 0.0,
    this.totalQuantity = 0.0,
    this.plannedTradeCount = 0,
    this.currentProfitRate = 0.0,
    this.sellTargetPrice = 0.0,
  });
}

class CalculationService {
  // [핵심 추가] 임시 환율. 나중에 API로 대체될 부분입니다.
  static const double exchangeRate = 1400.0; // 1달러 = 1400원 (가정)

  PortfolioState calculatePortfolio(Cycle cycle, double currentPrice) {
    if (cycle.tradeRecords.isEmpty) return PortfolioState();

    double totalBuyAmountInUsd = 0.0; // 계산은 달러 기준으로 진행
    double totalQuantity = 0.0;
    int plannedTradeCount = 0;

    for (var record in cycle.tradeRecords) {
      if (record.type == 'locBuy' || record.type == 'manualBuy') {
        totalBuyAmountInUsd += record.totalAmount;
        totalQuantity += record.quantity;
        if (record.isPlanned) plannedTradeCount++;
      } else { // 매도 기록 처리
        if (totalQuantity > 0) {
          double costPerShare = totalBuyAmountInUsd / totalQuantity;
          totalBuyAmountInUsd -= record.quantity * costPerShare;
          totalQuantity -= record.quantity;
        }
      }
    }
    
    if (totalQuantity <= 0) return PortfolioState();
    
    final double averageBuyPrice = totalBuyAmountInUsd / totalQuantity;
    final double totalEvaluationAmountInUsd = totalQuantity * currentPrice;
    final double currentProfitRate = totalBuyAmountInUsd > 0 ? (totalEvaluationAmountInUsd / totalBuyAmountInUsd - 1) * 100 : 0.0;
    final double sellTargetPrice = averageBuyPrice * (1 + (cycle.targetProfitPercentage / 100));

    return PortfolioState(
      averageBuyPrice: averageBuyPrice,
      totalBuyAmount: totalBuyAmountInUsd * exchangeRate, // [수정] 화면에 보여줄 총 매수 금액은 '원화'로 환산
      totalQuantity: totalQuantity,
      plannedTradeCount: plannedTradeCount,
      currentProfitRate: currentProfitRate,
      sellTargetPrice: sellTargetPrice,
    );
  }

  OrderGuide determineOrderGuide(Cycle cycle, PortfolioState state, double lastClosePrice) {
    final date = DateUtils.dateOnly(DateTime.now().subtract(const Duration(days: 1)));

    if (state.currentProfitRate >= cycle.targetProfitPercentage) {
      return OrderGuide(
        action: OrderActionType.marketSell,
        ticker: cycle.ticker,
        message: '목표 수익률 달성! 전량 시장가 매도하세요!',
        date: date,
      );
    }
    
    if (state.plannedTradeCount >= cycle.divisionCount) {
        return OrderGuide(
            action: OrderActionType.addFunds,
            ticker: cycle.ticker,
            message: '모든 분할 매수가 완료되었습니다. 위기 관리 가이드를 확인하세요.',
            date: date,
        );
    }

    // [핵심 수정] 1회 매수금(원화)을 환율로 나눠서 달러로 바꾼 뒤, 주식 수량을 계산합니다.
    final double amountPerDivisionInWon = cycle.amountPerDivision;
    final double amountPerDivisionInUsd = amountPerDivisionInWon / exchangeRate;
    // 최종 계산된 수량 (소수점 포함)
    final double exactQuantityToBuy = amountPerDivisionInUsd / lastClosePrice;
    
    return OrderGuide(
      action: OrderActionType.locBuy,
      ticker: cycle.ticker,
      message: '아래 내용으로 지정가(LOC) 매수 주문을 넣으세요.',
      price: lastClosePrice,
      // [수정] 사용자에게 보여줄 때는 정수로 변환 (소수점 버림)
      quantity: exactQuantityToBuy.floor().toDouble(), 
      date: date,
    );
  }
}
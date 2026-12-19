import 'package:flutter_test/flutter_test.dart';
import 'package:spendwise/core/utils/money_formatter.dart';
import 'package:spendwise/features/budgets/domain/entities/budget_progress.dart';
import 'package:spendwise/features/expenses/domain/entities/category_total.dart';
import 'package:spendwise/features/insights/domain/usecases/calculate_insights.dart';

void main() {
  const calculator = CalculateInsights();

  group('CalculateInsights PDF reference scenarios', () {
    test('forecast equals 366.83 for 142.00 on day 12 of 31', () {
      final forecast = calculator.calculateForecast(
        spentSoFar: 142.00,
        currentDay: 12,
        daysInMonth: 31,
      );
      expect(forecast, 366.83);
    });

    test('safe daily spend equals 8.32 for budget 300.00, spent 142.00, day 12 of 31', () {
      final safeDaily = calculator.calculateSafeDailySpend(
        budgetAmount: 300.00,
        spentSoFar: 142.00,
        currentDay: 12,
        daysInMonth: 31,
      );
      expect(safeDaily, 8.32);
    });

    test('change percent equals +18.3% from 120.00 to 142.00', () {
      final change = calculator.calculateChangePercent(
        currentTotal: 142.00,
        previousMonthTotal: 120.00,
      );
      expect(change, 18.3);
      expect(MoneyFormatter.formatSignedPercent(change!), '+18.3%');
    });

    test('budget status thresholds at 79%, 80%, and 100%', () {
      final at79 = calculator.evaluateBudgetStatus(
        budgetAmount: 100.0,
        spentSoFar: 79.0,
      );
      expect(at79.status, BudgetStatus.onTrack);
      expect(at79.percentUsed, 79.0);

      final at80 = calculator.evaluateBudgetStatus(
        budgetAmount: 100.0,
        spentSoFar: 80.0,
      );
      expect(at80.status, BudgetStatus.warning);
      expect(at80.percentUsed, 80.0);

      final at100 = calculator.evaluateBudgetStatus(
        budgetAmount: 100.0,
        spentSoFar: 100.0,
      );
      expect(at100.status, BudgetStatus.exceeded);
      expect(at100.percentUsed, 100.0);
    });
  });

  group('CalculateInsights edge cases', () {
    test('day 1 of month computes forecast and safe daily spend safely', () {
      final insights = calculator(
        monthTotal: 25.00,
        currentDay: 1,
        daysInMonth: 31,
        monthlyBudget: 325.00,
        previousMonthTotal: 20.00,
        categoryTotals: const [
          CategoryTotal(
            categoryId: 1,
            categoryName: 'Food',
            iconKey: 'restaurant',
            colorValue: 0xFFE65100,
            totalAmount: 25.00,
            expenseCount: 1,
            percentage: 100.0,
          ),
        ],
      );

      expect(insights.forecastTotal, 775.00);
      expect(insights.safeDailySpend, 10.00);
      expect(insights.topCategory?.categoryName, 'Food');
    });

    test('no budget returns null safeDailySpend and BudgetStatus.noBudget', () {
      final insights = calculator(
        monthTotal: 142.00,
        currentDay: 12,
        daysInMonth: 31,
        monthlyBudget: null,
        previousMonthTotal: 120.00,
        categoryTotals: const [],
      );

      expect(insights.safeDailySpend, isNull);
      expect(insights.budgetStatus, BudgetStatus.noBudget);
      expect(insights.topCategory, isNull);
    });

    test('no previous month data returns null changePercent', () {
      expect(
        calculator.calculateChangePercent(
          currentTotal: 142.00,
          previousMonthTotal: null,
        ),
        isNull,
      );
      expect(
        calculator.calculateChangePercent(
          currentTotal: 142.00,
          previousMonthTotal: 0.0,
        ),
        isNull,
      );
    });

    test(
      'budget of 0 returns safeDailySpend 0 and exceeded when spent > 0',
      () {
        final safe = calculator.calculateSafeDailySpend(
          budgetAmount: 0.0,
          spentSoFar: 10.0,
          currentDay: 12,
          daysInMonth: 31,
        );
        final evalSpent = calculator.evaluateBudgetStatus(
          budgetAmount: 0.0,
          spentSoFar: 10.0,
        );
        final evalZero = calculator.evaluateBudgetStatus(
          budgetAmount: 0.0,
          spentSoFar: 0.0,
        );

        expect(safe, 0.0);
        expect(evalSpent.status, BudgetStatus.exceeded);
        expect(evalZero.status, BudgetStatus.onTrack);
      },
    );
  });
}

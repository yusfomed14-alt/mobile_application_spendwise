import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import 'core/database/debug_expense_seeder.dart';
import 'core/database/spendwise_database.dart';
import 'core/utils/date_utils.dart';
import 'features/budgets/data/datasources/budget_local_datasource.dart';
import 'features/budgets/data/repositories/budget_repository_impl.dart';
import 'features/budgets/domain/usecases/delete_budget.dart';
import 'features/budgets/domain/usecases/get_budgets_by_month.dart';
import 'features/budgets/domain/usecases/upsert_budget.dart';
import 'features/budgets/presentation/providers/budget_provider.dart';
import 'features/categories/data/datasources/category_local_datasource.dart';
import 'features/categories/data/repositories/category_repository_impl.dart';
import 'features/categories/domain/usecases/add_category.dart';
import 'features/categories/domain/usecases/delete_category.dart';
import 'features/categories/domain/usecases/get_categories.dart';
import 'features/categories/domain/usecases/update_category.dart';
import 'features/categories/presentation/providers/category_provider.dart';
import 'features/expenses/data/datasources/expense_local_datasource.dart';
import 'features/expenses/data/repositories/expense_repository_impl.dart';
import 'features/expenses/domain/usecases/add_expense.dart';
import 'features/expenses/domain/usecases/delete_expense.dart';
import 'features/expenses/domain/usecases/get_all_expenses.dart';
import 'features/expenses/domain/usecases/get_category_totals.dart';
import 'features/expenses/domain/usecases/get_expenses_by_month.dart';
import 'features/expenses/domain/usecases/get_month_total.dart';
import 'features/expenses/domain/usecases/search_expenses.dart';
import 'features/expenses/domain/usecases/update_expense.dart';
import 'features/expenses/presentation/providers/expense_provider.dart';
import 'features/insights/domain/usecases/calculate_insights.dart';
import 'features/settings/data/datasources/settings_local_datasource.dart';
import 'features/settings/data/repositories/settings_repository_impl.dart';
import 'features/settings/domain/usecases/settings_usecases.dart';
import 'features/settings/presentation/providers/settings_provider.dart';

/// Manual dependency container wiring datasources, repositories, use cases, and providers.
class AppDependencies {
  AppDependencies({SpendWiseDatabase? database})
    : database = database ?? SpendWiseDatabase() {
    categoryDatasource = CategoryLocalDatasource(this.database);
    expenseDatasource = ExpenseLocalDatasource(this.database);
    budgetDatasource = BudgetLocalDatasource(this.database);
    settingsDatasource = SettingsLocalDatasource(this.database);

    categoryRepository = CategoryRepositoryImpl(categoryDatasource);
    expenseRepository = ExpenseRepositoryImpl(expenseDatasource);
    budgetRepository = BudgetRepositoryImpl(budgetDatasource);
    settingsRepository = SettingsRepositoryImpl(settingsDatasource);
  }

  final SpendWiseDatabase database;
  late final CategoryLocalDatasource categoryDatasource;
  late final ExpenseLocalDatasource expenseDatasource;
  late final BudgetLocalDatasource budgetDatasource;
  late final SettingsLocalDatasource settingsDatasource;

  late final CategoryRepositoryImpl categoryRepository;
  late final ExpenseRepositoryImpl expenseRepository;
  late final BudgetRepositoryImpl budgetRepository;
  late final SettingsRepositoryImpl settingsRepository;

  List<SingleChildWidget> createProviders() {
    return [
      Provider<SpendWiseDatabase>.value(value: database),
      if (kDebugMode)
        Provider<DebugExpenseSeeder>(
          create: (_) => DebugExpenseSeeder(database),
        ),
      ChangeNotifierProvider<SettingsProvider>(
        create: (_) => SettingsProvider(
          getSettings: GetSettings(settingsRepository),
          updateCurrency: UpdateCurrency(settingsRepository),
          updateThemeMode: UpdateThemeMode(settingsRepository),
          updateLanguage: UpdateLanguage(settingsRepository),
          updateLastCategory: UpdateLastCategory(settingsRepository),
          updateGeminiApiKey: UpdateGeminiApiKey(settingsRepository),
        )..loadSettings(),
      ),
      ChangeNotifierProvider<CategoryProvider>(
        create: (_) => CategoryProvider(
          getCategories: GetCategories(categoryRepository),
          addCategory: AddCategory(categoryRepository),
          updateCategory: UpdateCategory(categoryRepository),
          deleteCategory: DeleteCategory(categoryRepository),
        )..loadCategories(),
      ),
      ChangeNotifierProvider<ExpenseProvider>(
        create: (_) => ExpenseProvider(
          addExpense: AddExpense(expenseRepository),
          updateExpense: UpdateExpense(expenseRepository),
          deleteExpense: DeleteExpense(expenseRepository),
          getExpensesByMonth: GetExpensesByMonth(expenseRepository),
          getMonthTotal: GetMonthTotal(expenseRepository),
          getCategoryTotals: GetCategoryTotals(expenseRepository),
          searchExpenses: SearchExpenses(expenseRepository),
          getAllExpenses: GetAllExpenses(expenseRepository),
        )..loadMonthData(),
      ),
      ChangeNotifierProvider<BudgetProvider>(
        create: (_) => BudgetProvider(
          getBudgetsByMonth: GetBudgetsByMonth(budgetRepository),
          upsertBudget: UpsertBudget(budgetRepository),
          deleteBudget: DeleteBudget(budgetRepository),
          calculateInsights: const CalculateInsights(),
        )..loadBudgets(AppDateUtils.monthKey(DateTime.now())),
      ),
    ];
  }
}

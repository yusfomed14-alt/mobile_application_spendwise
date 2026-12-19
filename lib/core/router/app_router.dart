import 'package:material_ui/material_ui.dart';

import '../../features/categories/presentation/screens/category_manager_screen.dart';
import '../../features/expenses/domain/entities/expense.dart';
import '../../features/expenses/presentation/screens/add_edit_expense_screen.dart';
import '../../features/expenses/presentation/screens/all_expenses_screen.dart';
import '../../features/expenses/presentation/screens/main_shell_screen.dart';

/// Central named-route constants for SpendWise.
class AppRoutes {
  AppRoutes._();

  static const String home = '/';
  static const String addEditExpense = '/expense/form';
  static const String allExpenses = '/expenses';
  static const String categories = '/categories';
}

/// Single central Navigator router for SpendWise.
class AppRouter {
  AppRouter._();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.home:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const MainShellScreen(),
        );
      case AppRoutes.addEditExpense:
        final expense = settings.arguments as Expense?;
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => AddEditExpenseScreen(expense: expense),
        );
      case AppRoutes.allExpenses:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const AllExpensesScreen(),
        );
      case AppRoutes.categories:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const CategoryManagerScreen(),
        );
      default:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const MainShellScreen(),
        );
    }
  }
}

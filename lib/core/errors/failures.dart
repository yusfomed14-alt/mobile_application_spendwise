/// Domain-level failure hierarchy for SpendWise.
sealed class AppFailure {
  const AppFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Validation failure when user input violates business rules.
class ValidationFailure extends AppFailure {
  const ValidationFailure(super.message);
}

/// Database or local persistence failure.
class DatabaseFailure extends AppFailure {
  const DatabaseFailure(super.message);
}

/// Conflict failure such as duplicate name or deleting an in-use category.
class ConflictFailure extends AppFailure {
  const ConflictFailure(super.message);
}

/// Failure when a requested entity does not exist.
class NotFoundFailure extends AppFailure {
  const NotFoundFailure(super.message);
}

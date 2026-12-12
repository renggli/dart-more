/// The four different types of diff operations.
enum DiffOperationType {
  /// Replaces elements in source with elements in target.
  replace,

  /// Deletes elements from source.
  delete,

  /// Inserts elements into target.
  insert,

  /// Leaves elements unchanged.
  equal,
}

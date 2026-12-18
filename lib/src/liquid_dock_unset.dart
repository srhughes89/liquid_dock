/// Marks a [copyWith] argument that the caller did not pass.
///
/// Omit the argument to keep the current value. Pass null to clear a nullable
/// field. The same object is the default for every nullable styling argument
/// that supports clearing.
const Object liquidDockUnset = Object();

/// Resolves a nullable [copyWith] argument.
///
/// An integer literal is accepted for a [double] field, because a `double?`
/// parameter used to give that literal a double context.
T? liquidDockCopy<T>(Object? argument, T? current) {
  if (identical(argument, liquidDockUnset)) {
    return current;
  }
  if (argument is num && T == double) {
    return argument.toDouble() as T;
  }
  return argument as T?;
}

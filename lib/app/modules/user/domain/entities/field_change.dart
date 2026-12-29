/// One field of a partial update.
///
/// Hold it in a nullable property: a `null` property means "not sent, keep
/// the current value"; `FieldChange(null)` means "clear it"; `FieldChange(v)`
/// means "set it to v" (backend merge rules, constitution III).
class FieldChange<T> {
  const FieldChange(this.value);

  final T? value;

  bool get clears => value == null;

  @override
  bool operator ==(Object other) =>
      other is FieldChange<T> && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'FieldChange($value)';
}

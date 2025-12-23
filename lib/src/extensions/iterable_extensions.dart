extension IterableExtensions<T> on Iterable<T> {
  T? firstWhereOrNull(bool Function(T) test) {
    for (var element in this) {
      if (test(element)) return element;
    }
    return null;
  }

  Iterable<T> separateBy(T separator) {
    if (isEmpty) return this;
    return iterator.let((it) sync* {
      if (!it.moveNext()) return;
      yield it.current;
      while (it.moveNext()) {
        yield separator;
        yield it.current;
      }
    });
  }
}

extension ScopeFunctions<T> on T {
  R let<R>(R Function(T) block) => block(this);
}

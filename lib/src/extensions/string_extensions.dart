extension StringExtensions on String? {
  bool get isNullOrEmpty => this == null || this!.isEmpty;
  bool get isNotNullOrEmpty => this != null && this!.isNotEmpty;

  String get capitalize {
    if (isNullOrEmpty) return '';
    return '${this![0].toUpperCase()}${this!.substring(1)}';
  }

  String get titleCase {
    if (isNullOrEmpty) return '';
    return this!
        .split(' ')
        .map((str) => str.capitalize)
        .join(' ');
  }
}

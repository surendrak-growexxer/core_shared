extension NumExtensions on num {
  Duration get milliseconds => Duration(milliseconds: toInt());
  Duration get seconds => Duration(seconds: toInt());
  Duration get minutes => Duration(minutes: toInt());
  
  // Future helpers for formatting directly
  String toStringOrEmpty() => this == 0 ? '' : toString();
}

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Injectable clock returning the current local [DateTime].
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

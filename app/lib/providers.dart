import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:datanet/tokens.dart';

final highContrastProvider = StateProvider<bool>((ref) => false);

final tokensProvider = FutureProvider<DesignTokens>((ref) async {
  return DesignTokens.load();
});

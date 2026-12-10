import 'package:flutter/foundation.dart';

/// Whether the debug switches (fail next load / save, empty list) are shown.
///
/// Always on in debug builds. Release builds hide them unless built with
/// `--dart-define=DEBUG_TOOLS=true`, as the reviewer APK is, so every state
/// in the brief can still be checked on a phone without a debugger.
const bool showDebugTools = kDebugMode || bool.fromEnvironment('DEBUG_TOOLS');

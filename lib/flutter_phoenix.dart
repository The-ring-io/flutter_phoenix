library flutter_phoenix;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// Wrap your root App widget in this widget and call [Phoenix.rebirth] to restart your app.
class Phoenix extends StatefulWidget {
  final Widget child;

  const Phoenix({
    required this.child,
    super.key,
  });

  /// Restarts the nearest [Phoenix] above [context].
  ///
  /// Without a [context], or when no [Phoenix] is above it, restarts every mounted [Phoenix].
  static void rebirth([BuildContext? context]) {
    final nearest = context?.findAncestorStateOfType<_PhoenixState>();
    if (nearest != null) return nearest._restart();
    for (final state in _PhoenixState._mounted) {
      state._restart();
    }
  }

  @override
  State<Phoenix> createState() => _PhoenixState();
}

class _PhoenixState extends State<Phoenix> {
  static final Set<_PhoenixState> _mounted = <_PhoenixState>{};

  Key _key = UniqueKey();

  @override
  void initState() {
    super.initState();
    _mounted.add(this);
  }

  @override
  void dispose() {
    _mounted.remove(this);
    super.dispose();
  }

  void _restart() {
    final binding = WidgetsBinding.instance;

    // Marking an ancestor dirty mid-frame or mid-build throws, so wait for the frame end.
    // `debugBuilding` is debug-only, like that assertion.
    if (binding.schedulerPhase == SchedulerPhase.persistentCallbacks ||
        binding.buildOwner!.debugBuilding) {
      binding
        ..addPostFrameCallback((_) => _restart())
        ..ensureVisualUpdate();
    } else if (mounted) {
      setState(() => _key = UniqueKey());
    }
  }

  @override
  Widget build(BuildContext context) {
    return KeyedSubtree(
      key: _key,
      child: widget.child,
    );
  }
}

import 'package:flutter/widgets.dart';
import 'package:flutter_phoenix/flutter_phoenix.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('rebirth remounts child, parent rebuild keeps it',
      (tester) async {
    late StateSetter rebuildParent;
    await tester.pumpWidget(
      StatefulBuilder(
        builder: (_, setState) {
          rebuildParent = setState;
          return const Phoenix(child: _Probe());
        },
      ),
    );
    State<_Probe> probe() => tester.state(find.byType(_Probe));
    final initial = probe();

    rebuildParent(() {});
    await tester.pump();
    expect(probe(), same(initial));

    Phoenix.rebirth();
    await tester.pump();
    final reborn = probe();
    expect(reborn, isNot(same(initial)));

    Phoenix.rebirth(tester.element(find.byType(_Probe)));
    await tester.pump();
    expect(probe(), isNot(same(reborn)));
  });

  testWidgets('rebirth(context) remounts only the nearest Phoenix',
      (tester) async {
    const a = ValueKey<String>('a');
    const b = ValueKey<String>('b');
    await tester.pumpWidget(
      const Column(
        textDirection: TextDirection.ltr,
        children: <Widget>[
          Phoenix(child: _Probe(key: a)),
          Phoenix(child: _Probe(key: b)),
        ],
      ),
    );
    State<_Probe> probe(Key key) => tester.state(find.byKey(key));
    final initialA = probe(a);
    final initialB = probe(b);

    Phoenix.rebirth(tester.element(find.byKey(a)));
    await tester.pump();
    final rebornA = probe(a);
    expect(rebornA, isNot(same(initialA)));
    expect(probe(b), same(initialB));

    Phoenix.rebirth(tester.element(find.byType(Column)));
    await tester.pump();
    expect(probe(a), isNot(same(rebornA)));
    expect(probe(b), isNot(same(initialB)));
  });

  testWidgets('rebirth during build remounts on the next frame',
      (tester) async {
    var builds = 0;
    await tester.pumpWidget(
      Phoenix(
        child: Builder(
          builder: (context) {
            if (builds++ == 0) Phoenix.rebirth(context);
            return const _Probe();
          },
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    final initial = tester.state(find.byType(_Probe));

    await tester.pump();
    expect(tester.state(find.byType(_Probe)), isNot(same(initial)));
  });

  testWidgets('rebirth during a build outside a frame remounts later',
      (tester) async {
    var armed = false;
    late StateSetter markDirty;
    await tester.pumpWidget(
      Phoenix(
        child: StatefulBuilder(
          builder: (context, setState) {
            markDirty = setState;
            if (armed) {
              armed = false;
              Phoenix.rebirth(context);
            }
            return const _Probe();
          },
        ),
      ),
    );
    final initial = tester.state(find.byType(_Probe));

    armed = true;
    markDirty(() {});
    tester.binding.buildOwner!.buildScope(tester.binding.rootElement!);
    expect(tester.takeException(), isNull);

    await tester.pumpAndSettle();
    expect(tester.state(find.byType(_Probe)), isNot(same(initial)));
  });
}

class _Probe extends StatefulWidget {
  const _Probe({super.key});

  @override
  State<_Probe> createState() => _ProbeState();
}

class _ProbeState extends State<_Probe> {
  @override
  Widget build(BuildContext context) => const SizedBox();
}

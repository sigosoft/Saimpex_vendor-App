import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:saimpex_vendor/utils/open_over_home.dart';
import 'package:saimpex_vendor/utils/shared_controllers.dart';

class _Tabs extends GetxController {}

class _Profile extends GetxController {}

/// Like Home: shares its controllers and finds one of them in build.
class _Home extends StatefulWidget {
  const _Home();

  @override
  State<_Home> createState() => _HomeState();
}

class _HomeState extends State<_Home> {
  static final _shared = SharedControllers(
    put: () {
      Get.put(_Tabs(), permanent: true);
      Get.put(_Profile(), permanent: true);
    },
    remove: () {
      Get.delete<_Tabs>(force: true);
      Get.delete<_Profile>(force: true);
    },
  );

  @override
  void initState() {
    super.initState();
    _shared.attach();
  }

  @override
  void dispose() {
    _shared.detach();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => GetBuilder<_Tabs>(
        builder: (_) => Text('home closed: ${Get.find<_Profile>().isClosed}'),
      );
}

void main() {
  for (final homeOpen in [false, true]) {
    testWidgets('Home works after a notification order is closed '
        '(Home already open: $homeOpen)', (tester) async {
      await tester.pumpWidget(const GetMaterialApp(home: SizedBox()));
      if (homeOpen) {
        Get.offAll(() => const _Home());
        await tester.pumpAndSettle();
      }

      openOverHome(() => const _Home(), () => const Text('order'));
      await tester.pumpAndSettle();
      expect(find.text('order'), findsOneWidget);

      Get.back();
      await tester.pumpAndSettle();
      Get.find<_Tabs>().update();
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.text('home closed: false'), findsOneWidget);

      // Logout: nothing of this vendor stays behind.
      final profile = Get.find<_Profile>();
      Get.offAll(() => const Text('login'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(profile.isClosed, isTrue);
      expect(Get.isRegistered<_Profile>(), isFalse);
      expect(Get.isRegistered<_Tabs>(), isFalse);
    });
  }
}

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cinelink_bd/main.dart';
import 'package:cinelink_bd/services/storage_service.dart';
import 'package:cinelink_bd/services/tmdb_service.dart';
import 'package:cinelink_bd/state/app_controller.dart';

void main() {
  testWidgets('CineLink BD smoke test', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final controller = AppController(StorageService(), TmdbService());
    await controller.init();
    await tester.pumpWidget(CineLinkBdApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('সিনেলিংক বিডি'), findsOneWidget);
  });
}

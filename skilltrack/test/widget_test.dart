import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skilltrack/main.dart';
import 'package:skilltrack/providers/goal_provider.dart';
import 'package:skilltrack/services/storage_service.dart';

void main() {
  testWidgets('SkillTrack menampilkan dashboard', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await initializeDateFormatting('id_ID');
    final storage = await StorageService.create();

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => GoalProvider(storage),
        child: const SkillTrackApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('SkillTrack'), findsWidgets);
    expect(find.text('Belum ada target'), findsOneWidget);
  });
}

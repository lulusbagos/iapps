import 'package:flutter_test/flutter_test.dart';
import 'package:iapps/src/app/iapps_app.dart';

void main() {
  testWidgets('IApps command shell renders dynamic home', (tester) async {
    await tester.pumpWidget(const IAppsApp());

    expect(find.text('IApps Command'), findsOneWidget);
    expect(find.text('Executive Insight'), findsWidgets);
    expect(find.text('Dynamic Role Command Access'), findsWidgets);
  });
}

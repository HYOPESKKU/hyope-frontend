import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:hyope_frontend/models/hyope_models.dart';
import 'package:hyope_frontend/screens/user_settings_screen.dart';

void main() {
  final recipient = RecipientSummary(
    id: 7,
    firstName: '순자',
    lastName: '김',
    birthDate: DateTime(1945),
    gender: Gender.female,
    relation: '부모',
    phoneNumber: '010-0000-0000',
  );

  Widget settings() => MaterialApp(
        home: Scaffold(
          body: UserSettingsScreen(
            userRole: AppUserRole.guardian,
            userProfile: const UserProfile(
              id: 1,
              firstName: '길동',
              lastName: '홍',
              role: AppUserRole.guardian,
              phoneNumber: '010-0000-0000',
              email: 'a@b.c',
            ),
            recipient: recipient,
            callSchedule: null,
            dailyNewsAlertEnabled: true,
            riskChangeAlertEnabled: true,
            emergencySmsEnabled: true,
            onEditUserProfile: () {},
            onEditRecipient: () {},
            onDailyNewsAlertChanged: (_) {},
            onRiskChangeAlertChanged: (_) {},
            onEmergencySmsChanged: (_) {},
            onLogout: () {},
          ),
        ),
      );

  final button = find.widgetWithText(OutlinedButton, '지금 바로 통화걸기');

  Future<void> openDialog(WidgetTester tester) async {
    tester.view.physicalSize = const Size(430, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(settings());
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  testWidgets('버튼이 안부 전화 설정 박스 안에 있다', (tester) async {
    tester.view.physicalSize = const Size(430, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(settings());
    expect(tester.takeException(), isNull);
    final y = tester.getCenter(button).dy;
    expect(y, greaterThan(tester.getCenter(find.text('녹음 보관 기간')).dy));
    expect(y, lessThan(tester.getCenter(find.text('알림 설정')).dy));
  });

  testWidgets('취소하면 전화를 요청하지 않는다', (tester) async {
    var calls = 0;
    await http.runWithClient(() async {
      await openDialog(tester);
      expect(find.textContaining('김순자님께'), findsOneWidget);
      await tester.tap(find.text('취소'));
      await tester.pumpAndSettle();
    }, () => MockClient((_) async {
          calls++;
          return http.Response('', 202);
        }));
    expect(calls, 0);
  });

  testWidgets('확인하면 그 어르신에게 한 번만 요청하고, 처리 중에는 다시 누를 수 없다', (tester) async {
    final paths = <String>[];
    final reply = Completer<http.Response>();
    await http.runWithClient(() async {
      await openDialog(tester);
      await tester.tap(find.text('통화 걸기'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.widget<OutlinedButton>(button).onPressed, isNull);
      reply.complete(http.Response('', 202));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.textContaining('통화 요청을 보냈습니다'), findsOneWidget);
      expect(tester.widget<OutlinedButton>(button).onPressed, isNotNull);
    }, () => MockClient((request) {
          paths.add('${request.method} ${request.url.path}');
          return reply.future;
        }));
    expect(paths, ['POST /recipients/7/call-now']);
  });

  testWidgets('서버가 거절하면 실패를 알린다', (tester) async {
    await http.runWithClient(() async {
      await openDialog(tester);
      await tester.tap(find.text('통화 걸기'));
      await tester.pumpAndSettle();
      expect(find.textContaining('요청에 실패했습니다'), findsOneWidget);
    }, () => MockClient((_) async => http.Response('', 500)));
  });
}

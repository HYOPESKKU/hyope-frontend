import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:hyope_frontend/screens/signup_screen.dart';
import 'package:hyope_frontend/services/auth_service.dart';

Future<Map<String, dynamic>> register(String code, {int status = 201}) async {
  late Map<String, dynamic> sent;
  await http.runWithClient(
    () => AuthService().register(
      loginId: 'a',
      password: 'password1',
      firstName: 'a',
      lastName: 'b',
      birthDate: DateTime(1990),
      phoneNumber: '010',
      email: 'a@b',
      gender: 'MALE',
      inviteCode: code,
    ),
    () => MockClient((request) async {
      sent = jsonDecode(request.body) as Map<String, dynamic>;
      return http.Response('{}', status);
    }),
  );
  return sent;
}

void main() {
  test('초대 코드가 없으면 보호자로 가입한다', () async {
    final sent = await register('');
    expect(sent['role'], 'GUARDIAN');
    expect(sent.containsKey('inviteCode'), isFalse);
  });

  test('초대 코드가 있으면 코드와 함께 기관 가입을 요청한다', () async {
    final sent = await register('ABCD2345EFGH');
    expect(sent['role'], 'ORG_ADMIN');
    expect(sent['inviteCode'], 'ABCD2345EFGH');
  });

  test('초대 코드가 거절되면 코드가 잘못됐다고 안내한다', () {
    expect(
      register('WRONG', status: 403),
      throwsA(isA<AuthException>().having((e) => e.message, 'message', contains('초대 코드'))),
    );
  });

  testWidgets('가입 화면에 복지사 선택이 없고 초대 코드 칸이 있다', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SignupScreen()));
    expect(find.text('복지사(기관 관리자)'), findsNothing);
    expect(find.text('기관 초대 코드 (복지사만 입력)'), findsOneWidget);
  });
}

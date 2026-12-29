import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hyope_frontend/models/hyope_models.dart';
import 'package:hyope_frontend/screens/conversation_detail_screen.dart';

// 1-14: 통화를 누르면 대화 대신 요약과 영역별 상태를 보여준다.
void main() {
  final log = ConversationLog.fromJson({
    'id': 1, 'recipient_id': 1, 'startedAt': '2026-12-29T10:00:00',
    'endedAt': '2026-12-29T10:05:00', 'durationSec': 300, 'status': 'COMPLETED',
  });

  testWidgets('요약과 영역별 상태를 보여준다', (tester) async {
    final assessment = DailyAssessment.fromJson({
      'measuredAt': '2026-12-29T10:05:00',
      'summary': '건강: 통증 호소',
      'evidence': {
        'judgments': {'health': '문제있음', 'depression': '문제없음', 'anxiety': '미실시', 'cognitive': '부적절'},
      },
    });
    await tester.pumpWidget(MaterialApp(home: ConversationDetailScreen(log: log, assessment: assessment)));
    expect(find.text('건강: 통증 호소'), findsOneWidget);
    expect(find.text('확인 필요'), findsOneWidget);
    expect(find.text('양호'), findsOneWidget);
    expect(find.text('미실시'), findsOneWidget);
    expect(find.text('미확인'), findsNWidgets(3)); // 인지기능, 식사, 복약
  });

  testWidgets('부재중 통화와 예전 기록도 오류 없이 열린다', (tester) async {
    await tester.pumpWidget(MaterialApp(home: ConversationDetailScreen(log: log, assessment: null)));
    expect(find.text('이 통화에는 요약이 없습니다.'), findsOneWidget);
    expect(find.text('영역별 상태'), findsNothing);
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hyope_frontend/models/hyope_models.dart';
import 'package:hyope_frontend/utils/adherence_utils.dart';
import 'package:hyope_frontend/widgets/metric_widgets.dart';

// 1-4: 안 물은 영역은 점수가 아니라 '미실시'로 보여준다.
void main() {
  final assessment = DailyAssessment.fromJson({
    'measuredAt': '2026-12-29T10:00:00',
    'depressionScore': 1.0,
    'healthRisk': 1.0,
    'emotionalStability': 4.0,
    'cognitiveScore': 4.0,
    'overallRisk': 1.0,
    'incompleteCategories': ['우울'],
    'notAskedCategories': ['불안', '인지기능'],
  });

  test('안 물은 영역과 답을 못 얻은 영역을 구분한다', () {
    expect(assessment.isCategoryComplete('인지기능'), isFalse);
    expect(assessment.missingLabel('인지기능'), '미실시');
    expect(assessment.missingLabel('우울'), '미확인');
    expect(assessment.isCategoryComplete('신체건강'), isTrue);
  });

  test('안 물은 영역의 채움값으로 위험 설명을 만들지 않는다', () {
    final text = riskDetailComment(assessment, 100, 100);
    expect(text, isNot(contains('인지')));
    expect(text, isNot(contains('정서')));
  });

  testWidgets('지표 카드에 미실시로 표시된다', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SizedBox(
          width: 200,
          child: MetricSummaryCard(
            title: '인지 지표',
            subtitle: '',
            score: null,
            missingLabel: assessment.missingLabel('인지기능'),
            values: const [null],
            dates: [assessment.measuredAt],
            currentIndex: 0,
            color: Colors.green,
            icon: Icons.help,
            lowGood: false,
            helpDescription: '',
          ),
        ),
      ),
    ));
    expect(find.text('미실시'), findsWidgets);
    expect(find.text('미확인'), findsNothing);
  });
}

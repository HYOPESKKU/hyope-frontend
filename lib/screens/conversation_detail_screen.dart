import 'package:flutter/material.dart';

import '../models/hyope_models.dart';

/// 통화 한 건의 요약과 영역별 상태. 어르신이 하신 말은 서버가 보내지 않는다.
class ConversationDetailScreen extends StatelessWidget {
  final ConversationLog log;
  final DailyAssessment? assessment;

  const ConversationDetailScreen({
    super.key,
    required this.log,
    required this.assessment,
  });

  static const _areas = {
    'health': '건강',
    'depression': '우울',
    'anxiety': '불안',
    'cognitive': '인지기능',
    'meal': '식사',
    'medication': '복약',
  };

  static (String, Color) _status(String? judgment) => switch (judgment) {
        '문제없음' => ('양호', const Color(0xFF2FB86E)),
        '문제있음' => ('확인 필요', const Color(0xFFE74747)),
        '미실시' => ('미실시', const Color(0xFF9AA2B4)),
        _ => ('미확인', const Color(0xFF9AA2B4)),
      };

  @override
  Widget build(BuildContext context) {
    final summary = assessment?.summary.trim() ?? '';
    final judgments = assessment?.judgments ?? const <String, String?>{};

    return Scaffold(
      appBar: AppBar(
        title: const Text('통화 내역 상세'),
        backgroundColor: const Color(0xFFF5F7FB),
        surfaceTintColor: Colors.transparent,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _Section(
                  title: log.status.label,
                  child: Text('${log.durationSec ~/ 60}분 ${log.durationSec % 60}초'),
                ),
                _Section(
                  title: '통화 요약',
                  child: Text(
                    summary.isEmpty ? '이 통화에는 요약이 없습니다.' : summary,
                    style: const TextStyle(height: 1.5),
                  ),
                ),
                if (judgments.isNotEmpty)
                  _Section(
                    title: '영역별 상태',
                    child: Column(
                      children: [
                        for (final area in _areas.entries)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 5),
                            child: Row(
                              children: [
                                Expanded(child: Text(area.value)),
                                Text(
                                  _status(judgments[area.key]).$1,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: _status(judgments[area.key]).$2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                const Text(
                  '어르신의 사생활을 지키기 위해 대화 내용은 저장하거나 보여드리지 않습니다.',
                  style: TextStyle(fontSize: 12, color: Color(0xFF8A92A6)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final Widget child;

  const _Section({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE7EAF2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

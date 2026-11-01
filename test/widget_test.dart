import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_learn/app/job_market_theme.dart';
import 'package:flutter_learn/features/opportunities/domain/job_posting.dart';
import 'package:flutter_learn/features/opportunities/presentation/widgets/opportunity_card.dart';

JobPosting sampleJob() => JobPosting(
  id: 'test-job',
  title: 'Firmware Engineer',
  employer: 'Example',
  location: 'Sydney NSW',
  family: JobFamily.engineeringEce,
  specialisation: 'Embedded',
  seniority: SeniorityBand.junior,
  seniorityEvidence: SeniorityEvidence.title,
  postedAge: '3 days ago',
  competition: CompetitionSnapshot(
    checkedAt: DateTime.now(),
    source: 'Test fixture',
    scopeNote: 'Test fixture',
    reportedCount: 2,
    volumeLabel: 'Low',
  ),
  seekUrl: 'https://au.seek.com/job/123',
  skills: ['C'],
  requirements: [],
);

void main() {
  testWidgets('standard wheel scrolling keeps buttons clickable', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    var clicks = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView(
            controller: controller,
            children: [
              const SizedBox(height: 160),
              TextButton(
                onPressed: () => clicks++,
                child: const Text('Open listing'),
              ),
              const SizedBox(height: 2000),
            ],
          ),
        ),
      ),
    );
    controller.position.pointerScroll(100);
    await tester.pump(const Duration(milliseconds: 16));
    expect(controller.offset, 100);
    await tester.tap(find.text('Open listing'));
    await tester.pumpAndSettle();
    expect(clicks, 1);
  });

  testWidgets('job title can be selected without opening the listing', (
    tester,
  ) async {
    var opens = 0;
    String? selection;
    await tester.pumpWidget(
      MaterialApp(
        theme: JobMarketTheme.light.copyWith(platform: TargetPlatform.macOS),
        home: Scaffold(
          body: SelectionArea(
            onSelectionChanged: (content) => selection = content?.plainText,
            child: SingleChildScrollView(
              child: OpportunityCard(job: sampleJob(), onOpen: () => opens++),
            ),
          ),
        ),
      ),
    );
    final rect = tester.getRect(find.text('Firmware Engineer'));
    final start = Offset(rect.left + 2, rect.center.dy);
    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: start);
    await tester.pump();
    await gesture.down(start);
    await tester.pump();
    await gesture.moveTo(start + const Offset(60, 0));
    await tester.pump();
    await gesture.moveTo(start + const Offset(160, 0));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();
    expect(selection, isNotEmpty);
    expect(opens, 0);
    await tester.tap(find.text('Open on SEEK'));
    await tester.pumpAndSettle();
    expect(opens, 1);
    await gesture.removePointer();
  });

  for (final theme in [JobMarketTheme.light, JobMarketTheme.dark]) {
    testWidgets('${theme.brightness.name} badge text meets 7:1 contrast', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Builder(
            builder: (context) {
              for (final volume in ['Low', 'Medium', 'High', null]) {
                final foreground = JobMarketTheme.volumeForeground(
                  context,
                  volume,
                );
                final background = JobMarketTheme.volumeBackground(
                  context,
                  volume,
                );
                final lighter = foreground.computeLuminance();
                final darker = background.computeLuminance();
                final contrast = lighter > darker
                    ? (lighter + 0.05) / (darker + 0.05)
                    : (darker + 0.05) / (lighter + 0.05);
                expect(
                  contrast,
                  greaterThanOrEqualTo(volume == null ? 4.5 : 7),
                );
              }
              return const SizedBox();
            },
          ),
        ),
      );
    });
  }
}

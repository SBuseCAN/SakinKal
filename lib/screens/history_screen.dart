import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../providers/mood_provider.dart';
import '../providers/panic_provider.dart';
import '../widgets/tremor_chart.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final panicState = ref.watch(panicProvider);
    final moodState = ref.watch(moodProvider);
    final formatter = DateFormat('dd.MM.yyyy HH:mm');

    return Scaffold(
      appBar: AppBar(title: const Text('Kriz Gecmisi')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Titreme Trendi', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 10),
          TremorChart(events: panicState.history),
          const SizedBox(height: 20),
          Text('Kriz Kayitlari', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 10),
          if (panicState.history.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text('Henuz kriz kaydi yok.'),
            ),
          ...panicState.history.map((event) {
            final parsed = DateTime.tryParse(event.timestampIso);
            final dateText = parsed == null ? event.timestampIso : formatter.format(parsed);

            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                tileColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                title: Text('Tetikleyici: ${event.trigger}'),
                subtitle: Text(
                  'Zaman: $dateText\nTepe siddet: ${event.peakMagnitude.toStringAsFixed(2)} m/s²\nDurum: ${event.outsideSafeZone ? 'Guvenli alan disi' : 'Guvenli alan ici'}',
                ),
              ),
            );
          }),
          const SizedBox(height: 20),
          Text('Mood Check-in', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 10),
          if (moodState.entries.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text('Henuz mood check-in kaydi yok.'),
            ),
          ...moodState.entries.take(20).map((entry) {
            final parsed = DateTime.tryParse(entry.scheduledIso);
            final dateText = parsed == null ? entry.scheduledIso : formatter.format(parsed);
            final status = entry.score != null
                ? 'Skor: ${entry.score}'
                : entry.missed
                    ? 'Cevapsiz (acil takip)'
                    : 'Bekliyor';

            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                title: Text('Check-in: $dateText'),
                subtitle: Text(status),
                trailing: entry.score != null
                    ? null
                    : PopupMenuButton<int>(
                        onSelected: (score) {
                          ref.read(moodProvider.notifier).answerCheckin(entry.id, score);
                        },
                        itemBuilder: (_) {
                          return List<PopupMenuEntry<int>>.generate(
                            5,
                            (index) => PopupMenuItem<int>(
                              value: index + 1,
                              child: Text('Skor ${index + 1}'),
                            ),
                          );
                        },
                      ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
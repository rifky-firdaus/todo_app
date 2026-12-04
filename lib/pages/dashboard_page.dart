
import 'package:flutter/material.dart';

import '../repositories/task_repository.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final _repo = TaskRepository();

  late final Future<List<Object>> _future = Future.wait([
    _repo.getSummary(),
    _repo.getSummaryPerCategory(),
  ]);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
      ),

      body: FutureBuilder<List<Object>>(
        future: _future,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final s = snapshot.data![0] as TaskSummary;

          final perKategori =
              snapshot.data![1] as List<Map<String, Object?>>;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 1.6,
                children: [
                  SummaryCard(
                    'Total',
                    s.total,
                    Icons.list,
                    Colors.indigo,
                  ),
                  SummaryCard(
                    'Selesai',
                    s.selesai,
                    Icons.check_circle,
                    Colors.green,
                  ),
                  SummaryCard(
                    'Belum',
                    s.belum,
                    Icons.pending_actions,
                    Colors.orange,
                  ),
                  SummaryCard(
                    'Terlambat',
                    s.terlambat,
                    Icons.warning,
                    Colors.red,
                  ),
                ],
              ),

              const SizedBox(height: 24),

              const Text(
                'Progres per kategori',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),

              for (final r in perKategori)
                _progres(
                  r['name'] as String,
                  r['selesai'] as int,
                  r['total'] as int,
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _progres(String nama, int selesai, int total) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$nama ($selesai/$total selesai)'),
          const SizedBox(height: 4),
          LinearProgressIndicator(
            value: total == 0 ? 0 : selesai / total,
          ),
        ],
      ),
    );
  }
}

class SummaryCard extends StatelessWidget {
  const SummaryCard(
    this.label,
    this.value,
    this.icon,
    this.color, {
    super.key,
  });

  final String label;
  final int value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: color),
            Text(
              '$value',
              style: Theme.of(context)
                  .textTheme
                  .headlineMedium,
            ),
            Text(label),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final taskProvider = Provider.of<TaskProvider>(context, listen: false);

    return Scaffold(
      appBar: AppBar(title: const Text('Past Targets')),
      body: FutureBuilder<Map<String, List<String>>>(
        future: taskProvider.fetchHistory(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text("No history found. Start your first day!", 
                style: TextStyle(color: Colors.grey)),
            );
          }

          final history = snapshot.data!;
          final dates = history.keys.toList()..sort((a, b) => b.compareTo(a));

          return ListView.builder(
            padding: const EdgeInsets.all(15),
            itemCount: dates.length,
            itemBuilder: (context, index) {
              final date = dates[index];
              final tasks = history[date]!;

              return Card(
                color: const Color(0xFF1F1F1F),
                margin: const EdgeInsets.only(bottom: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                child: ExpansionTile(
                  title: Text(date, style: const TextStyle(fontWeight: FontWeight.bold)),
                  leading: const Icon(Icons.calendar_today, color: Colors.purpleAccent),
                  children: tasks.map((task) => ListTile(
                    leading: const Icon(Icons.check_circle_outline, size: 20, color: Colors.greenAccent),
                    title: Text(task, style: const TextStyle(color: Colors.white70)),
                  )).toList(),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

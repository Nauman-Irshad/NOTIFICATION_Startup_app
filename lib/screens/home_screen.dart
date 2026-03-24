import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../services/notification_service.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final taskProvider = Provider.of<TaskProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Focus'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () => Navigator.pushNamed(context, '/history'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Today's 6 Targets",
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 10),
            Text(
              "You must fill all 6 lines to clear today's notification.",
              style: TextStyle(color: Colors.grey[400]),
            ),
            const SizedBox(height: 30),
            ...List.generate(6, (index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 15),
                child: TextField(
                  onChanged: (val) => taskProvider.updateTask(index, val),
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: "Task ${index + 1}...",
                    hintStyle: TextStyle(color: Colors.grey[600]),
                    prefixIcon: Icon(Icons.circle_outlined, 
                        color: taskProvider.todayTasks[index].isNotEmpty 
                            ? Colors.purpleAccent 
                            : Colors.grey),
                    filled: true,
                    fillColor: Colors.grey[900],
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(height: 20),
            if (!taskProvider.isSubmitted)
              SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  onPressed: taskProvider.canSubmit 
                    ? () async {
                        await taskProvider.submitTasks();
                        await NotificationService.cancelNotification();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Tasks Submitted! Notification Cleared.")),
                        );
                      } 
                    : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purpleAccent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: const Text("SUBMIT & CLEAR NOTIFICATION", 
                    style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              )
            else
              Column(
                children: [
                  const Text("Today's tasks are locked in.", 
                    style: TextStyle(color: Colors.greenAccent)),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final path = await taskProvider.generateWallpaper();
                        if (path != null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text("Wallpaper saved to: $path")),
                          );
                        }
                      },
                      icon: const Icon(Icons.wallpaper),
                      label: const Text("SET AS WALLPAPER"),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.purpleAccent,
                        side: const BorderSide(color: Colors.purpleAccent),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:provider/provider.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/completed_task_item.dart';

class CompletedScreen extends StatefulWidget {
  const CompletedScreen({super.key});

  @override
  State<CompletedScreen> createState() => _CompletedScreenState();
}

class _CompletedScreenState extends State<CompletedScreen> {
  @override
  void initState() {
    super.initState();
  }

  List<Task> _getSortedCompletedTasks(TaskProvider taskProvider) {
    final tasks = List<Task>.from(taskProvider.completedTasks);
    tasks.sort((a, b) => 
      (b.completedAt ?? b.createdAt).compareTo(a.completedAt ?? a.createdAt)
    );
    return tasks;
  }

  Future<void> _uncompleteTask(Task task) async {
    final taskProvider = Provider.of<TaskProvider>(context, listen: false);
    await taskProvider.toggleTaskCompletion(task.id);
    
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Task moved back to active tasks'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () async {
            await taskProvider.toggleTaskCompletion(task.id);
          },
        ),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Future<void> _deleteTask(Task task) async {
    final taskProvider = Provider.of<TaskProvider>(context, listen: false);
    await taskProvider.deleteTask(task.id);
    
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Task permanently deleted'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  Future<void> _clearAllCompleted() async {
    final taskProvider = Provider.of<TaskProvider>(context, listen: false);
    final completedTasks = taskProvider.completedTasks;
    
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Completed Tasks?'),
        content: const Text(
          'This will permanently delete all completed tasks. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: AppTheme.errorRed,
            ),
            child: const Text('Delete All'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      for (final task in completedTasks) {
        await taskProvider.deleteTask(task.id);
      }
      
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('All completed tasks cleared'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TaskProvider>(
      builder: (context, taskProvider, child) {
        final completedTasks = _getSortedCompletedTasks(taskProvider);
        
        return Scaffold(
          appBar: AppBar(
            title: const Text('Completed'),
            actions: [
              if (completedTasks.isNotEmpty)
                IconButton(
                  icon: const Icon(Icons.delete_sweep),
                  onPressed: _clearAllCompleted,
                  tooltip: 'Clear all completed',
                ),
            ],
          ),
          body: taskProvider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : _buildBody(completedTasks),
        );
      },
    );
  }

  Widget _buildBody(List<Task> completedTasks) {
    if (completedTasks.isEmpty) {
      return _buildEmptyState();
    }

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Icon(
                Icons.check_circle,
                size: 18,
                color: AppTheme.successGreen,
              ),
              const SizedBox(width: 8),
              Text(
                '${completedTasks.length} ${completedTasks.length == 1 ? 'task' : 'tasks'} completed',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.successGreen,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async {
              final taskProvider = Provider.of<TaskProvider>(context, listen: false);
              await taskProvider.loadTasks();
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: completedTasks.length,
              itemBuilder: (context, index) {
                final task = completedTasks[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Slidable(
                    key: ValueKey(task.id),
                    endActionPane: ActionPane(
                      motion: const DrawerMotion(),
                      children: [
                        SlidableAction(
                          onPressed: (_) => _deleteTask(task),
                          backgroundColor: AppTheme.errorRed,
                          foregroundColor: Colors.white,
                          icon: Icons.delete,
                          label: 'Delete',
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ],
                    ),
                    startActionPane: ActionPane(
                      motion: const DrawerMotion(),
                      children: [
                        SlidableAction(
                          onPressed: (_) => _uncompleteTask(task),
                          backgroundColor: AppTheme.warningOrange,
                          foregroundColor: Colors.white,
                          icon: Icons.undo,
                          label: 'Undo',
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ],
                    ),
                    child: CompletedTaskItem(
                      task: task,
                      onTap: () => _uncompleteTask(task),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.check_circle_outline,
              size: 120,
              color: AppTheme.grey300,
            ),
            const SizedBox(height: 24),
            Text(
              'No completed tasks',
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    color: AppTheme.grey400,
                  ),
            ),
            const SizedBox(height: 12),
            Text(
              'Complete tasks to see them here',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppTheme.grey400,
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}


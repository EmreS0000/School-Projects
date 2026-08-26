import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/todo_provider.dart';

/// ============================================
/// TODO SCREEN - STATENOTIFIERPROVIDER ÖRNEĞİ
/// ============================================

class TodoScreen extends ConsumerWidget {
  const TodoScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Filtrelenmiş todo listesi
    final todos = ref.watch(filteredTodosProvider);
    final filter = ref.watch(todoFilterProvider);
    
    // İstatistikler
    final totalCount = ref.watch(totalTodoCountProvider);
    final completedCount = ref.watch(completedTodoCountProvider);
    final uncompletedCount = ref.watch(uncompletedTodoCountProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('StateNotifierProvider - Todos'),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
        actions: [
          // Menü
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'complete_all':
                  ref.read(todoProvider.notifier).completeAll();
                  break;
                case 'clear_completed':
                  ref.read(todoProvider.notifier).removeCompleted();
                  break;
                case 'clear_all':
                  _showClearAllDialog(context, ref);
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'complete_all',
                child: Text('Tümünü Tamamla'),
              ),
              const PopupMenuItem(
                value: 'clear_completed',
                child: Text('Tamamlananları Sil'),
              ),
              const PopupMenuItem(
                value: 'clear_all',
                child: Text('Tümünü Sil'),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // İstatistik kartı
          Card(
            margin: const EdgeInsets.all(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStatItem('Toplam', totalCount, Colors.blue),
                  _buildStatItem('Tamamlanmış', completedCount, Colors.green),
                  _buildStatItem('Bekleyen', uncompletedCount, Colors.orange),
                ],
              ),
            ),
          ),

          // Filtre butonları
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: _buildFilterChip(
                    ref,
                    'Tümü',
                    TodoFilter.all,
                    filter == TodoFilter.all,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildFilterChip(
                    ref,
                    'Tamamlanmış',
                    TodoFilter.completed,
                    filter == TodoFilter.completed,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildFilterChip(
                    ref,
                    'Bekleyen',
                    TodoFilter.uncompleted,
                    filter == TodoFilter.uncompleted,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Todo listesi
          Expanded(
            child: todos.isEmpty
                ? _buildEmptyState(filter)
                : ListView.builder(
                    itemCount: todos.length,
                    itemBuilder: (context, index) {
                      final todo = todos[index];
                      return Dismissible(
                        key: Key(todo.id),
                        background: Container(
                          color: Colors.red,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 16),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        direction: DismissDirection.endToStart,
                        onDismissed: (_) {
                          ref.read(todoProvider.notifier).removeTodo(todo.id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('"${todo.title}" silindi'),
                              action: SnackBarAction(
                                label: 'Geri Al',
                                onPressed: () {
                                  // Undo özelliği için StateNotifier'a
                                  // undo metodu eklenebilir
                                },
                              ),
                            ),
                          );
                        },
                        child: Card(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 4,
                          ),
                          child: ListTile(
                            leading: Checkbox(
                              value: todo.isCompleted,
                              onChanged: (_) {
                                ref.read(todoProvider.notifier).toggleTodo(todo.id);
                              },
                            ),
                            title: Text(
                              todo.title,
                              style: TextStyle(
                                decoration: todo.isCompleted
                                    ? TextDecoration.lineThrough
                                    : null,
                                color: todo.isCompleted
                                    ? Colors.grey
                                    : Colors.black,
                              ),
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline),
                              color: Colors.red,
                              onPressed: () {
                                ref.read(todoProvider.notifier).removeTodo(todo.id);
                              },
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddTodoDialog(context, ref),
        backgroundColor: Colors.purple,
        icon: const Icon(Icons.add),
        label: const Text('Yeni Todo'),
      ),
    );
  }

  Widget _buildStatItem(String label, int value, Color color) {
    return Column(
      children: [
        Text(
          value.toString(),
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChip(
    WidgetRef ref,
    String label,
    TodoFilter filter,
    bool isSelected,
  ) {
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) {
        ref.read(todoFilterProvider.notifier).state = filter;
      },
    );
  }

  Widget _buildEmptyState(TodoFilter filter) {
    String message;
    switch (filter) {
      case TodoFilter.completed:
        message = 'Henüz tamamlanmış todo yok';
        break;
      case TodoFilter.uncompleted:
        message = 'Bekleyen todo yok! 🎉';
        break;
      default:
        message = 'Henüz todo eklenmemiş.\nYeni bir todo ekleyin.';
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  void _showAddTodoDialog(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Yeni Todo Ekle'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Todo başlığı girin...',
            border: OutlineInputBorder(),
          ),
          autofocus: true,
          onSubmitted: (value) {
            if (value.trim().isNotEmpty) {
              ref.read(todoProvider.notifier).addTodo(value.trim());
              Navigator.pop(context);
            }
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                ref.read(todoProvider.notifier).addTodo(controller.text.trim());
                Navigator.pop(context);
              }
            },
            child: const Text('Ekle'),
          ),
        ],
      ),
    );
  }

  void _showClearAllDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tümünü Sil'),
        content: const Text('Tüm todo\'ları silmek istediğinizden emin misiniz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal'),
          ),
          ElevatedButton(
            onPressed: () {
              ref.read(todoProvider.notifier).clearAll();
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
  }
}

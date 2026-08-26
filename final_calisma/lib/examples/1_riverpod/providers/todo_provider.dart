import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/todo_model.dart';

/// ============================================
/// STATENOTIFIERPROVIDER - KOMPLEKS STATE YÖNETİMİ
/// ============================================
/// 
/// StateNotifierProvider, karmaşık state mantığı için kullanılır.
/// Immutable state pattern ile çalışır.
/// 
/// KULLANIM ALANLARI:
/// - Liste yönetimi (CRUD)
/// - Form validation
/// - Shopping cart
/// - Kompleks business logic

/// TodoList için StateNotifier
class TodoNotifier extends StateNotifier<List<TodoModel>> {
  TodoNotifier() : super([]) {
    // İlk todo'ları ekle
    _loadInitialTodos();
  }

  /// İlk verileri yükle
  void _loadInitialTodos() {
    state = [
      TodoModel(id: '1', title: 'Riverpod öğren'),
      TodoModel(id: '2', title: 'Flutter master ol'),
      TodoModel(id: '3', title: 'Uygulama yayınla'),
    ];
  }

  /// Yeni todo ekle
  void addTodo(String title) {
    final newTodo = TodoModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
    );
    
    // Immutable güncelleme - yeni liste oluştur
    state = [...state, newTodo];
  }

  /// Todo'yu tamamlanmış olarak işaretle
  void toggleTodo(String id) {
    state = [
      for (final todo in state)
        if (todo.id == id)
          todo.copyWith(isCompleted: !todo.isCompleted)
        else
          todo,
    ];
  }

  /// Todo sil
  void removeTodo(String id) {
    state = state.where((todo) => todo.id != id).toList();
  }

  /// Tamamlanmış todo'ları sil
  void removeCompleted() {
    state = state.where((todo) => !todo.isCompleted).toList();
  }

  /// Tüm todo'ları tamamla
  void completeAll() {
    state = [
      for (final todo in state) todo.copyWith(isCompleted: true),
    ];
  }

  /// Tüm todo'ları sil
  void clearAll() {
    state = [];
  }
}

/// TodoNotifier için provider
final todoProvider = StateNotifierProvider<TodoNotifier, List<TodoModel>>((ref) {
  return TodoNotifier();
});

/// ============================================
/// COMPUTED PROVIDERS - TÜRETİLMİŞ STATE
/// ============================================

/// Tamamlanmış todo sayısı
final completedTodoCountProvider = Provider<int>((ref) {
  final todos = ref.watch(todoProvider);
  return todos.where((todo) => todo.isCompleted).length;
});

/// Tamamlanmamış todo sayısı
final uncompletedTodoCountProvider = Provider<int>((ref) {
  final todos = ref.watch(todoProvider);
  return todos.where((todo) => !todo.isCompleted).length;
});

/// Tüm todo sayısı
final totalTodoCountProvider = Provider<int>((ref) {
  final todos = ref.watch(todoProvider);
  return todos.length;
});

/// Filtrelenmiş todo'lar
enum TodoFilter { all, completed, uncompleted }

final todoFilterProvider = StateProvider<TodoFilter>((ref) => TodoFilter.all);

final filteredTodosProvider = Provider<List<TodoModel>>((ref) {
  final filter = ref.watch(todoFilterProvider);
  final todos = ref.watch(todoProvider);

  switch (filter) {
    case TodoFilter.completed:
      return todos.where((todo) => todo.isCompleted).toList();
    case TodoFilter.uncompleted:
      return todos.where((todo) => !todo.isCompleted).toList();
    case TodoFilter.all:
    default:
      return todos;
  }
});

/// ============================================
/// KULLANIM ÖRNEKLERİ
/// ============================================

/// 1. TODO EKLEME
/// ```dart
/// ref.read(todoProvider.notifier).addTodo('Yeni görev');
/// ```

/// 2. TODO TOGGLE
/// ```dart
/// ref.read(todoProvider.notifier).toggleTodo(todoId);
/// ```

/// 3. COMPUTED VALUE OKUMA
/// ```dart
/// final completedCount = ref.watch(completedTodoCountProvider);
/// ```

/// 4. FİLTRELENMİŞ LİSTE
/// ```dart
/// final todos = ref.watch(filteredTodosProvider);
/// ```

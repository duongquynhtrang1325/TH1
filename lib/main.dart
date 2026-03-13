import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

// 1. Model Todo
class Todo {
  String id;
  String title;
  bool isCompleted;

  Todo({required this.id, required this.title, this.isCompleted = false});
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Todo App',
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      home: const TodoListScreen(),
    );
  }
}

class TodoListScreen extends StatefulWidget {
  const TodoListScreen({super.key});

  @override
  State<TodoListScreen> createState() => _TodoListScreenState();
}

class _TodoListScreenState extends State<TodoListScreen> {
  // Danh sách công việc mẫu
  final List<Todo> _todos = [
    Todo(id: '1', title: 'Học Flutter', isCompleted: false),
    Todo(id: '2', title: 'Làm bài tập', isCompleted: true),
    Todo(id: '3', title: 'Đọc sách', isCompleted: false),
  ];

  // Trạng thái bộ lọc: 0 = Tất cả, 1 = Chưa xong, 2 = Đã xong
  int _filterStatus = 0;

  // Hàm lấy danh sách hiển thị theo bộ lọc
  List<Todo> get _filteredTodos {
    if (_filterStatus == 1) {
      return _todos.where((todo) => !todo.isCompleted).toList();
    } else if (_filterStatus == 2) {
      return _todos.where((todo) => todo.isCompleted).toList();
    }
    return _todos;
  }

  // Hàm thêm hoặc sửa công việc
  void _showTodoDialog({Todo? todo}) {
    final isEditing = todo != null;
    final TextEditingController controller = TextEditingController(
      text: isEditing ? todo.title : '',
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isEditing ? 'Sửa công việc' : 'Thêm công việc mới'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Nhập nội dung công việc...',
            border: OutlineInputBorder(),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () {
              final text = controller.text.trim();

              // Validate: không cho nhập rỗng
              if (text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Vui lòng nhập nội dung!'),
                    backgroundColor: Colors.red,
                  ),
                );
                return;
              }

              setState(() {
                if (isEditing) {
                  // Sửa công việc
                  todo.title = text;
                } else {
                  // Thêm công việc mới
                  _todos.add(Todo(id: DateTime.now().toString(), title: text));
                }
              });

              Navigator.of(ctx).pop();

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    isEditing
                        ? 'Đã cập nhật công việc!'
                        : 'Đã thêm công việc mới!',
                  ),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: Text(isEditing ? 'Lưu' : 'Thêm'),
          ),
        ],
      ),
    );
  }

  // Hàm xóa công việc với dialog xác nhận
  void _deleteTodo(String id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: const Text('Bạn có chắc chắn muốn xóa công việc này?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              setState(() {
                _todos.removeWhere((item) => item.id == id);
              });
              Navigator.of(ctx).pop();

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Đã xóa công việc!'),
                  backgroundColor: Colors.orange,
                ),
              );
            },
            child: const Text('Xóa', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // Hàm đổi trạng thái hoàn thành
  void _toggleStatus(Todo todo) {
    setState(() {
      todo.isCompleted = !todo.isCompleted;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Danh sách công việc'),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
        elevation: 2,
      ),
      body: Column(
        children: [
          // Khu vực bộ lọc
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildFilterButton('Tất cả', 0),
                _buildFilterButton('Chưa xong', 1),
                _buildFilterButton('Đã xong', 2),
              ],
            ),
          ),
          const Divider(height: 1),
          // Danh sách công việc
          Expanded(
            child: _filteredTodos.isEmpty
                ? const Center(
                    child: Text(
                      'Không có công việc nào',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: _filteredTodos.length,
                    itemBuilder: (context, index) {
                      final todo = _filteredTodos[index];
                      return TodoItemWidget(
                        todo: todo,
                        onToggle: () => _toggleStatus(todo),
                        onEdit: () => _showTodoDialog(todo: todo),
                        onDelete: () => _deleteTodo(todo.id),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showTodoDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }

  // Widget nút bộ lọc
  Widget _buildFilterButton(String text, int statusValue) {
    final isSelected = _filterStatus == statusValue;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: isSelected ? Colors.blueAccent : Colors.grey[200],
            foregroundColor: isSelected ? Colors.white : Colors.black87,
            elevation: isSelected ? 4 : 1,
            padding: const EdgeInsets.symmetric(vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          onPressed: () {
            setState(() {
              _filterStatus = statusValue;
            });
          },
          child: Text(
            text,
            style: TextStyle(
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }
}

// Widget hiển thị từng item trong danh sách
class TodoItemWidget extends StatelessWidget {
  final Todo todo;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const TodoItemWidget({
    super.key,
    required this.todo,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Checkbox(
          value: todo.isCompleted,
          onChanged: (_) => onToggle(),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        ),
        title: Text(
          todo.title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            decoration: todo.isCompleted ? TextDecoration.lineThrough : null,
            color: todo.isCompleted ? Colors.grey : Colors.black87,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.blue),
              onPressed: onEdit,
              tooltip: 'Sửa',
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: onDelete,
              tooltip: 'Xóa',
            ),
          ],
        ),
      ),
    );
  }
}

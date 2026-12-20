import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'DetailScreen.dart';

/// Simple model representing a single habit item on the Home Screen.
class HabitItem {
  final String id;
  final String title;
  final String category;
  final String duration;
  final IconData icon;
  bool isDone;

  HabitItem({
    required this.id,
    required this.title,
    required this.category,
    required this.duration,
    required this.icon,
    this.isDone = false,
  });
}

/// Home Screen implementing Tasks 1–6:
/// - Top bar with drawer menu & settings action
/// - Personalized greeting & empty-state prompt
/// - To Do / Done sections with swipe-to-complete and cards
/// - FAB to add new habits
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _username = 'User';

  final List<HabitItem> _habits = [
    HabitItem(
      id: '1',
      title: 'Morning Hydration',
      category: 'Health',
      duration: '5 min',
      icon: Icons.water_drop_outlined,
      isDone: false,
    ),
    HabitItem(
      id: '2',
      title: 'Read Flutter Docs',
      category: 'Learning',
      duration: '20 min',
      icon: Icons.menu_book_outlined,
      isDone: false,
    ),
    HabitItem(
      id: '3',
      title: 'Evening Stretch',
      category: 'Wellness',
      duration: '10 min',
      icon: Icons.self_improvement_outlined,
      isDone: true,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadUsername();
  }

  /// Loads the saved username from SharedPreferences for the welcome banner.
  Future<void> _loadUsername() async {
    final prefs = await SharedPreferences.getInstance();
    final savedName = prefs.getString('username');
    if (savedName != null && savedName.trim().isNotEmpty && mounted) {
      setState(() => _username = savedName.trim());
    }
  }

  /// Adds a new habit via a lightweight dialog triggered by the '+' FAB.
  Future<void> _addHabitDialog() async {
    final titleController = TextEditingController();
    final categoryController = TextEditingController(text: 'General');
    final durationController = TextEditingController(text: '10 min');

    final created = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Habit'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: 'Habit title'),
            ),
            TextField(
              controller: categoryController,
              decoration: const InputDecoration(labelText: 'Category / tag'),
            ),
            TextField(
              controller: durationController,
              decoration: const InputDecoration(labelText: 'Duration (e.g. 15 min)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Add'),
          ),
        ],
      ),
    );

    if (created == true && titleController.text.trim().isNotEmpty) {
      setState(() {
        _habits.add(
          HabitItem(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            title: titleController.text.trim(),
            category: categoryController.text.trim().isEmpty
                ? 'General'
                : categoryController.text.trim(),
            duration: durationController.text.trim().isEmpty
                ? '10 min'
                : durationController.text.trim(),
            icon: Icons.check_circle_outline,
          ),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final todoHabits = _habits.where((h) => !h.isDone).toList();
    final doneHabits = _habits.where((h) => h.isDone).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('To Do'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Profile & Settings',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Open Settings / Profile screen')),
              );
            },
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          children: [
            const DrawerHeader(
              child: Align(
                alignment: Alignment.bottomLeft,
                child: Text(
                  'Menu',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.tune),
              title: const Text('Configure'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: const Text('Personal Info'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.bar_chart),
              title: const Text('Reports'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.notifications_outlined),
              title: const Text('Notifications'),
              onTap: () => Navigator.pop(context),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Sign Out'),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
      body: _habits.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Use the + button to create some habits!',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16),
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Hello $_username!',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 4),
                const Text('Swipe right on an activity to mark as done.'),
                const SizedBox(height: 16),
                _buildSection('To Do', todoHabits, allowSwipeToDone: true),
                const SizedBox(height: 20),
                _buildSection('Done', doneHabits, allowSwipeToDone: false),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addHabitDialog,
        tooltip: 'Add Habit',
        child: const Icon(Icons.add),
      ),
    );
  }

  /// Renders a titled section (To Do or Done) containing habit cards.
  Widget _buildSection(
    String heading,
    List<HabitItem> items, {
    required bool allowSwipeToDone,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(heading, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        if (items.isEmpty)
          Text(
            allowSwipeToDone ? 'No pending habits.' : 'No completed habits yet.',
            style: const TextStyle(color: Colors.grey),
          )
        else
          ...items.map((habit) {
            final card = Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: CircleAvatar(child: Icon(habit.icon)),
                title: Text(
                  habit.title,
                  style: TextStyle(
                    decoration:
                        habit.isDone ? TextDecoration.lineThrough : null,
                  ),
                ),
                subtitle: Text('${habit.category} • ${habit.duration}'),
                trailing: Checkbox(
                  value: habit.isDone,
                  onChanged: (val) {
                    setState(() => habit.isDone = val ?? false);
                  },
                ),
                onTap: () {
                    onTap: () {
  // Build the map expected by the lab's DetailScreen snippet.
  final selectedItem = {
    'title': habit.title,
    'description':
        '${habit.category} • ${habit.duration} • ${habit.isDone ? 'Done' : 'To Do'}',
  };

  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => DetailScreen(item: selectedItem),
    ),
  );
},
                //   Navigator.push(
                //     context,
                //     MaterialPageRoute(
                //       builder: (_) => HabitDetailScreen(habit: habit),
                //     ),
                //   );
                },
              ),
            );

            if (!allowSwipeToDone) return card;

            return Dismissible(
              key: ValueKey(habit.id),
              direction: DismissDirection.startToEnd,
              background: Container(
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.only(left: 20),
                color: Colors.green,
                child: const Icon(Icons.check, color: Colors.white),
              ),
              onDismissed: (_) {
                setState(() => habit.isDone = true);
              },
              child: card,
            );
          }),
      ],
    );
  }
}

/// Detail screen target for Task 4 navigation verification.
class HabitDetailScreen extends StatelessWidget {
  final HabitItem habit;

  const HabitDetailScreen({super.key, required this.habit});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(habit.title)),
      body: Padding(
  padding: const EdgeInsets.all(16.0),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Duration: ${habit.duration}'),
      Text('Status: ${habit.isDone ? "Done" : "To Do"}'),
    ],
  ),
),
    );
  }
}
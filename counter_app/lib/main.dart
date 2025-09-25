import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:counter_globalstate/counter_globalstate.dart';

/// The piece that jumpstarts the code, introducing globalstate to the widget tree
void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => GlobalState(), // <-- create a GlobalState instance
      child: const MyCounter(),
    ),
  );
}

/// le root widget of all
class MyCounter extends StatelessWidget {
  const MyCounter({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Counters',
      theme: ThemeData(primarySwatch: Colors.purple),
      home: const MainMenu(),
    );
  }
}

/// main menu that displays the list of counters
class MainMenu extends StatelessWidget {
  const MainMenu({super.key});

  @override
  Widget build(BuildContext context) {
    final globalState = context.watch<GlobalState>();

    return Scaffold(
      appBar: AppBar(title: const Text("Le Main Menu")),
      body: globalState.counters.isEmpty
          ? const Center(child: Text("No counters yet. Tap + to add one.")) // shows this in case that there's no counters yet
          : ReorderableListView.builder(
              itemCount: globalState.counters.length,
              onReorder: globalState.reOrder,
              itemBuilder: (context, index) {
                final counter = globalState.counters[index];
                return Card(
                  key: ValueKey(counter),
                  color: counter.color.withValues(alpha: 0.2),
                  child: ListTile(
                    title: Text(counter.label, style: TextStyle(color: counter.color)),
                    subtitle: Text("Value: ${counter.value}"),
                    onTap: () { // the button that holds the options listed below 
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CounterScreen(index: index),
                        ),
                      );
                    },
                    trailing: PopupMenuButton<String>(
                      onSelected: (choice) {
                        if (choice == "Rename") {
                          _showRenameDialog(context, globalState, index, counter.label);
                        } else if (choice == "Change Color") {
                          _showColorPicker(context, globalState, index, counter.color);
                        } else if (choice == "Delete") {
                          globalState.delCounter(index);
                        }
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(value: "Rename", child: Text("Rename")),
                        const PopupMenuItem(value: "Change Color", child: Text("Change Color")),
                        const PopupMenuItem(value: "Delete", child: Text("Delete")),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => globalState.addCounter(),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showRenameDialog(BuildContext context, GlobalState state, int index, String currentLabel) {
    final controller = TextEditingController(text: currentLabel);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Rename Counter"),
        content: TextField(controller: controller),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () {
              state.updateLabel(index, controller.text);
              Navigator.pop(context);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  void _showColorPicker(BuildContext context, GlobalState state, int index, Color currentColor) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Pick a color"),
        content: Wrap(
          children: Colors.primaries.map((color) {
            return GestureDetector(
              onTap: () {
                state.updateColor(index, color);
                Navigator.pop(context);
              },
              child: Container(
                margin: const EdgeInsets.all(4),
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.black12),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

/// displays a menu that allows the manipulation of a counter's value
class CounterScreen extends StatelessWidget {
  final int index;
  const CounterScreen({required this.index, super.key});

  @override
  Widget build(BuildContext context) {
    final globalState = context.watch<GlobalState>();
    final counter = globalState.counters[index];

    return Scaffold(
      appBar: AppBar(title: Text(counter.label)),
      body: Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          TweenAnimationBuilder<double>(
            key: ValueKey(counter.value),
            tween: Tween(begin: 1, end: 1.2),
            duration: const Duration(milliseconds: 200),
            builder: (context, scale, child) {
              return Transform.scale(
                scale: scale,
                child: Text(
                  'Counter Value: ${counter.value}',
                  style: TextStyle(fontSize: 32, color: counter.color),
                ),
              );
            },
            onEnd: () {}, // could reset scale if needed
          ),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: () => globalState.increment(index),
            child: const Text("Increment"),
          ),
          ElevatedButton(
            onPressed: () => globalState.decrement(index),
            child: const Text("Decrement"),
          ),
          if (counter.message.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(counter.message, style: const TextStyle(color: Colors.red)),
          ],
        ]),
      ),
    );
  }
}
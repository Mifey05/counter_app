import "package:flutter/material.dart";

/// Represents a "counter"
class Counter{
  int value;
  String message;
  String label;
  Color color;

  Counter({this.value = 0, this.message = "", this.label= "Counter", Color? color,}) : color = color ?? Colors.grey;
}

/// Manages the list of counter
class GlobalState extends ChangeNotifier{
  final List<Counter> counters = [];

  /// adds a counter with cyclicly repeating colors
  void addCounter(){
    final nextIndex = counters.length;
    final newColor = Colors.primaries[nextIndex % Colors.primaries.length];
    counters.add(Counter(color: newColor));
    notifyListeners();
  }

  /// deletes a selected counter
  void delCounter(int i){
    if(i>= 0 && i < counters.length){
    counters.removeAt(i);
    notifyListeners();
    }
  }

  /// updates the name of a counter
  void updateLabel(int i, String newLabel) {
    counters[i].label = newLabel;
    notifyListeners();
  }

  /// updates the color of the selected counter
  void updateColor(int i, Color newColor) {
    counters[i].color = newColor;
    notifyListeners();
  }

  /// adds a single value to a counter
  void increment(int i){
    counters[i].value++;
    counters[i].message="";
    notifyListeners();
  }

  /// removes a single value to a counter
  void decrement(int i){
    if(counters[i].value>0){
      counters[i].value--;
      counters[i].message = "";
    } else {
      counters[i].message = "Can't decrement beyond 0!";
    }
    notifyListeners();
  }
  /// logic behind the drag and drop mechanic of reordering the counter list
  void reOrder(int oldIndex, int newIndex) {
    if (newIndex > oldIndex) newIndex--;
    final item = counters.removeAt(oldIndex);
    counters.insert(newIndex, item);
    notifyListeners();
  }
}
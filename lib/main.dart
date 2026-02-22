import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const FlashcardApp());

class FlashcardApp extends StatelessWidget {
  const FlashcardApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flashcard Sprint',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.deepPurple),
      home: const FlashcardScreen(),
    );
  }
}

class FlashcardScreen extends StatefulWidget {
  const FlashcardScreen({super.key});
  @override
  State<FlashcardScreen> createState() => _FlashcardScreenState();
}

class _FlashcardScreenState extends State<FlashcardScreen> {
  bool isRevealed = false;
  List<Map<String, String>> cards = [];
  int currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadCards();
  }

  Future<void> _loadCards() async {
    final prefs = await SharedPreferences.getInstance();
    final String? cardsJson = prefs.getString('flashcards');
    if (cardsJson != null) {
      setState(() {
        cards = List<Map<String, String>>.from(
          json.decode(cardsJson).map((item) => Map<String, String>.from(item)),
        );
      });
    } else {
      setState(() {
        cards = [{"q": "What is Flutter?", "a": "A UI toolkit for building apps!"}];
      });
    }
  }

  Future<void> _saveCards() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('flashcards', json.encode(cards));
  }

  void _addCard(String q, String a) {
    setState(() {
      cards.add({"q": q, "a": a});
    });
    _saveCards();
  }

  // NEW: Delete Card Logic
  void _deleteCard() {
    if (cards.length > 1) {
      setState(() {
        cards.removeAt(currentIndex);
        // Adjust index if we deleted the last card
        if (currentIndex >= cards.length) {
          currentIndex = cards.length - 1;
        }
        isRevealed = false;
      });
      _saveCards();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("You need at least one card!")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (cards.isEmpty) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      appBar: AppBar(
        title: const Text("Patrick's Flashcards"),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: _deleteCard, // Delete requirement
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Card(
              elevation: 8,
              child: Container(
                width: 300, height: 200,
                alignment: Alignment.center,
                padding: const EdgeInsets.all(20),
                child: Text(
                  isRevealed ? cards[currentIndex]['a']! : cards[currentIndex]['q']!,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      currentIndex = (currentIndex + 1) % cards.length;
                      isRevealed = false;
                    });
                  },
                  child: const Text("Next Card"),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: () => setState(() => isRevealed = !isRevealed),
                  child: Text(isRevealed ? "Show Question" : "Reveal Answer"),
                ),
              ],
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddCardDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddCardDialog() {
    TextEditingController qController = TextEditingController();
    TextEditingController aController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Add New Card"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: qController, decoration: const InputDecoration(labelText: "Question")),
            TextField(controller: aController, decoration: const InputDecoration(labelText: "Answer")),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () {
              if (qController.text.isNotEmpty && aController.text.isNotEmpty) {
                _addCard(qController.text, aController.text);
              }
              Navigator.pop(context);
            },
            child: const Text("Add"),
          ),
        ],
      ),
    );
  }
}
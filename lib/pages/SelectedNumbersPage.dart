import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:offlinebingo/config/wining_pattern.dart';
import 'package:offlinebingo/widgets/AnimatedWinnerDialog.dart';
import 'package:offlinebingo/widgets/pattern_grid.dart';

class SelectedNumbersPage extends StatefulWidget {
  final List<int> selectedNumbers;
  final List<Map<String, dynamic>> cards;
  final List<int> generatedNumbers;

  const SelectedNumbersPage({
    super.key,
    required this.selectedNumbers,
    required this.cards,
    required this.generatedNumbers,
  });

  @override
  State<SelectedNumbersPage> createState() => _SelectedNumbersPageState();
}

class _SelectedNumbersPageState extends State<SelectedNumbersPage> {
  final TextEditingController _controller = TextEditingController();
  final AudioPlayer _audioPlayer = AudioPlayer();

  Map<String, dynamic>? _foundCard;
  bool? _isWinner;
  int? _lastSearchedId;

  bool isPatternCompleted(List<String> pattern, Map<String, dynamic> card) {
    for (final cell in pattern) {
      final number = card[cell];
      if (number == null || !widget.generatedNumbers.contains(number)) {
        return false;
      }
    }
    return true;
  }

  bool checkAnyTwoLineWin(Map<String, dynamic> card) {
    for (final pattern in BingoPatterns.anyTwoLine) {
      if (isPatternCompleted(pattern, card)) {
        return true;
      }
    }
    return false;
  }

  List<List<int>> convertCardToGrid(Map<String, dynamic> card) {
    return List.generate(5, (index) {
      return [
        card['b${index + 1}'],
        card['i${index + 1}'],
        card['n${index + 1}'],
        card['g${index + 1}'],
        card['o${index + 1}'],
      ];
    });
  }

 Future<void> searchCard(String input) async {
  final id = int.tryParse(input);
  if (id == null || id == _lastSearchedId) return;
  _lastSearchedId = id;

  if (!widget.selectedNumbers.contains(id)) {
    setState(() {
      _foundCard = null;
      _isWinner = null;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("❌ Card number not found.")),
    );
    return;
  }

  final card = widget.cards.firstWhere(
    (c) => c['cardId'] == id,
    orElse: () => {},
  );

  if (card.isEmpty) {
    setState(() {
      _foundCard = null;
      _isWinner = null;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("❌ Card data not found.")),
    );
    return;
  }

  final win = checkAnyTwoLineWin(card);

  setState(() {
    _foundCard = card;
    _isWinner = win;
  });

  try {
    await _audioPlayer.stop();
    await _audioPlayer.setAsset("assets/sounds/${win ? 'win.ogg' : 'lose.ogg'}");
    _audioPlayer.play();
  } catch (e) {
    debugPrint("Audio error: $e");
  }

  if (win) {
    // Show animated winner dialog
    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const AnimatedWinnerDialog(),
      );
    }
  }
}

  @override
  void dispose() {
    _controller.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final grid = _foundCard != null ? convertCardToGrid(_foundCard!) : null;
    final screenWidth = MediaQuery.of(context).size.width;
    final gridWidth = screenWidth * 0.9; // 90% width for grid & header

    return Scaffold(
      backgroundColor: const Color(0xFF1E1E2E),
      appBar: AppBar(
        title: const Text("Search Bingo Card"),
        backgroundColor: const Color(0xFF1E1E2E),
        foregroundColor: Colors.amberAccent,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              onChanged: searchCard,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: "🔍 Enter Card ID",
                labelStyle: const TextStyle(color: Colors.amberAccent),
                filled: true,
                fillColor: Colors.grey[850],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 24),
            if (_foundCard != null && grid != null)
              Container(
                width: gridWidth,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[850],
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.6),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 12),
                    PatternGrid(
                      pattern: grid,
                      generatedNumbers: widget.generatedNumbers,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      _isWinner == true
                          ? " WINNER!"
                          : "No Winner",
                      style: TextStyle(
                        fontSize: 18,
                        color: _isWinner == true ? Colors.greenAccent : Colors.redAccent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

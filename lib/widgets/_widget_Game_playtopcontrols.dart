import 'package:flutter/material.dart';
import 'package:offlinebingo/widgets/_patternShowPage.dart';

class TopControlsBar extends StatelessWidget {
  final bool isPaused;
  final bool isMuted;
  final bool isLoading;
  final TextEditingController controller;
  final VoidCallback togglePauseResume;
  final VoidCallback toggleMute;
  final Future<void> Function() onPlayGame;
  final void Function({int? openCardNumber}) onSearch;

  const TopControlsBar({
    super.key,
    required this.isPaused,
    required this.isMuted,
    required this.isLoading,
    required this.controller,
    required this.togglePauseResume,
    required this.toggleMute,
    required this.onPlayGame,
    required this.onSearch,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(8),
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.blueGrey[900],
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _iconTextButton(
              icon: isPaused ? Icons.play_circle : Icons.pause_circle,
              label: isPaused ? "Resume" : "Pause",
              color: Colors.amber,
              onPressed: togglePauseResume,
            ),
            _iconTextButton(
              icon: isMuted ? Icons.volume_off : Icons.volume_up,
              label: isMuted ? "Muted" : "Sound",
              color: Colors.cyanAccent,
              onPressed: toggleMute,
            ),
            _iconTextButton(
              icon: Icons.rotate_left_rounded,
              label: "Play Game",
              color: Colors.lightGreenAccent,
              onPressed: onPlayGame,
            ),
            _iconTextButton(
              icon: Icons.pattern,
              label: "Pattern",
              color: Colors.deepOrangeAccent,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const PatternShowPage()),
                );
              },
            ),
            // _iconTextButton(
            //   icon: Icons.search,
            //   label: "Search",
            //   color: Colors.deepPurpleAccent,
            //   onPressed: () {
            //     final input = controller.text.trim();
            //     final number = int.tryParse(input);
            //     controller.clear();
            //     onSearch(openCardNumber: number);
            //   },
            // ),
            _iconTextButton(
              icon: Icons.search,
              label: "Search",
              color: Colors.deepPurpleAccent,
              onPressed: () {
                if (!isPaused) {
                  togglePauseResume(); // Pause the game if playing
                }
                final input = controller.text.trim();
                final number = int.tryParse(input);
                controller.clear();
                onSearch(openCardNumber: number);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _iconTextButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback? onPressed,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Column(
        children: [
          InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(30),
            child: Container(
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.4),
                    blurRadius: 5,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(12),
              child: Icon(icon, color: color, size: 26),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

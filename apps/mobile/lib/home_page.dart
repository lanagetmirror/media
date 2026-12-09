import 'package:material_ui/material_ui.dart';

import 'main.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.app});

  final AppState app;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Media Player', style: text.headlineMedium),
              const SizedBox(height: 8),
              Text(
                'Plays local video and audio files with the right picture and sound.',
                style: text.bodyLarge?.copyWith(color: Colors.white70),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: app.pickAndPlay,
                  icon: const Icon(Icons.folder_open),
                  label: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: Text('Open a file'),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text('While playing', style: text.titleSmall),
              const SizedBox(height: 8),
              for (final (gesture, action) in _gestures)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 170,
                        child: Text(gesture, style: const TextStyle(color: Colors.white70)),
                      ),
                      Expanded(child: Text(action)),
                    ],
                  ),
                ),
              const SizedBox(height: 16),
              Text(
                'You can also open a video from your file manager: '
                'tap it, then choose Media Player.',
                style: text.bodySmall?.copyWith(color: Colors.white54),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

const _gestures = <(String, String)>[
  ('Tap', 'Show or hide controls'),
  ('Double-tap left / right', 'Back / forward 10 seconds'),
  ('Swipe left or right', 'Seek'),
  ('Swipe up/down, right side', 'Volume'),
  ('Swipe up/down, left side', 'Brightness'),
];

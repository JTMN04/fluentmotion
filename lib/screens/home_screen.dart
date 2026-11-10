import 'package:flutter/material.dart';
import '../services/avatar_controller.dart';
import '../services/sign_library.dart';
import '../services/sign_player.dart';
import '../services/speech_service.dart';
import '../theme/app_motion.dart';
import '../widgets/avatar_stage.dart';
import '../widgets/pressable_label.dart';
import '../widgets/stage_headline.dart';
import '../widgets/status_line.dart';
import '../widgets/talk_button.dart';
import '../widgets/top_bar.dart';
import '../widgets/transcript_view.dart';
import 'pose_lab_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final SpeechService _speech = SpeechService();
  final AvatarController _avatar = AvatarController();
  final SignLibrary _library = SignLibrary();
  late final SignPlayer _player;
  String _handled = '';

  @override
  void initState() {
    super.initState();
    _library.load();
    _player = SignPlayer(avatar: _avatar, library: _library);
    _speech.addListener(_onSpeech);
  }

  void _onSpeech() {
    if (!_speech.isFinal) {
      _handled = '';
      return;
    }
    if (_speech.words.isNotEmpty && _speech.words != _handled) {
      _handled = _speech.words;
      _player.playText(_speech.words);
    }
  }

  @override
  void dispose() {
    _speech.removeListener(_onSpeech);
    _speech.dispose();
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: ListenableBuilder(
            listenable: _speech,
            builder: (context, _) {
              final hasWords = _speech.words.isNotEmpty;
              return Column(
                children: [
                  TopBar(
                    trailing: PressableLabel(
                      text: 'POSE LAB',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const PoseLabScreen(),
                        ),
                      ),
                    ),
                  ),
                  Expanded(child: AvatarStage(avatar: _avatar)),
                  SizedBox(
                    height: 104,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: AnimatedSwitcher(
                        duration: AppMotion.medium,
                        switchInCurve: AppMotion.curve,
                        child: hasWords
                            ? TranscriptView(
                                key: const ValueKey('transcript'),
                                words: _speech.words,
                                isFinal: _speech.isFinal,
                              )
                            : const StageHeadline(key: ValueKey('headline')),
                      ),
                    ),
                  ),
                  StatusLine(message: _speech.error),
                  TalkButton(
                    listening: _speech.listening,
                    onPressed: _speech.toggle,
                  ),
                  const SizedBox(height: 32),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

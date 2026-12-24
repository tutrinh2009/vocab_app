import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../models/vocab.dart';

class FlashcardScreen extends StatefulWidget {
  final List<VocabModel> vocabs;
  final VoidCallback? onDataChanged;

  const FlashcardScreen({
    super.key,
    required this.vocabs,
    this.onDataChanged,
  });

  @override
  State<FlashcardScreen> createState() => _FlashcardScreenState();
}

class _FlashcardScreenState extends State<FlashcardScreen> {
  final FlutterTts _tts = FlutterTts();
  int _currentIndex = 0;
  bool _isFlipped = false;

  @override
  void initState() {
    super.initState();
    _tts.setLanguage('en-US');
    _tts.setSpeechRate(0.5);
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  Future<void> _speak(String text) async {
    await _tts.speak(text);
  }

  void _nextCard() {
    if (widget.vocabs.isEmpty) return;
    setState(() {
      _currentIndex = (_currentIndex + 1) % widget.vocabs.length;
      _isFlipped = false;
    });
  }

  void _prevCard() {
    if (widget.vocabs.isEmpty) return;
    setState(() {
      _currentIndex =
          (_currentIndex - 1 + widget.vocabs.length) % widget.vocabs.length;
      _isFlipped = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.vocabs.isEmpty) {
      return const Scaffold(
        backgroundColor: Color(0xFFF6F8FC),
        body: Center(
          child: Text('Chưa có từ vựng nào để ôn tập. Hãy quay lại tab Từ vựng!'),
        ),
      );
    }

    final vocab = widget.vocabs[_currentIndex];
    final learnedCount = widget.vocabs.where((v) => v.isLearned).length;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FC),
      appBar: AppBar(
        title: const Text('Ôn tập Flashcard'),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Text(
                'Đã thuộc: $learnedCount/${widget.vocabs.length}',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF15803D),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Thẻ ${_currentIndex + 1} / ${widget.vocabs.length}  •  ${vocab.level}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF4B5563),
                ),
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: () => setState(() => _isFlipped = !_isFlipped),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: 420,
                  constraints: const BoxConstraints(minHeight: 260),
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: _isFlipped ? const Color(0xFFEEF2FF) : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: _isFlipped
                          ? const Color(0xFF818CF8)
                          : const Color(0xFFDCE2EE),
                      width: 1.5,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 12,
                        offset: Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _isFlipped ? 'Nghĩa & Ví dụ' : 'Chạm vào thẻ để xem nghĩa',
                        style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                      ),
                      const SizedBox(height: 20),
                      if (!_isFlipped) ...[
                        Text(
                          vocab.word,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF111827),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${vocab.phonetic} ${vocab.partOfSpeech}',
                          style: const TextStyle(
                            fontSize: 15,
                            color: Color(0xFF4B5563),
                          ),
                        ),
                        const SizedBox(height: 16),
                        IconButton.filledTonal(
                          onPressed: () => _speak(vocab.word),
                          icon: const Icon(Icons.volume_up_rounded),
                          tooltip: 'Phát âm',
                        ),
                      ] else ...[
                        Text(
                          vocab.meaning,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E3A8A),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          vocab.example,
                          textAlign: TextAlign.center,
                          maxLines: 4,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFF374151),
                            height: 1.4,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                alignment: WrapAlignment.center,
                children: [
                  OutlinedButton.icon(
                    onPressed: _prevCard,
                    icon: const Icon(Icons.arrow_back_rounded),
                    label: const Text('Trước'),
                  ),
                  FilledButton.icon(
                    onPressed: () {
                      setState(() => vocab.isLearned = !vocab.isLearned);
                      widget.onDataChanged?.call();
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: vocab.isLearned
                          ? const Color(0xFF15803D)
                          : const Color(0xFF2F55D4),
                    ),
                    icon: Icon(
                      vocab.isLearned
                          ? Icons.check_circle_rounded
                          : Icons.check_circle_outline,
                    ),
                    label: Text(vocab.isLearned ? 'Đã thuộc' : 'Đánh dấu thuộc'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _nextCard,
                    icon: const Icon(Icons.arrow_forward_rounded),
                    label: const Text('Tiếp'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
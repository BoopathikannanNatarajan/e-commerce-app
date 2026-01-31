import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';

class VoiceInput extends StatefulWidget {
  final void Function(String) onResult;
  final String hintText;

  const VoiceInput({super.key, required this.onResult, this.hintText = 'Tap mic and speak'});

  @override
  State<VoiceInput> createState() => _VoiceInputState();
}

class _VoiceInputState extends State<VoiceInput> {
  final SpeechToText _stt = SpeechToText();
  bool _isListening = false;
  String _lastWords = '';

  @override
  void initState() {
    super.initState();
    // optional: initialize early
    _initStt();
  }

  Future<void> _initStt() async {
    try {
      await _stt.initialize(
        onError: (e) => debugPrint('STT init error: $e'),
        onStatus: (s) => debugPrint('STT status: $s'),
      );
    } catch (e) {
      debugPrint('STT init failed: $e');
    }
  }

  // add your startListening logic here (uses widget.onResult)
  void startListening() async {
    final available = await _stt.initialize();
    if (available) {
      setState(() => _isListening = true);
      _stt.listen(
        onResult: (result) {
          setState(() {
            _lastWords = result.recognizedWords;
          });
          // forward result to parent screen
          widget.onResult(_lastWords);
        },
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 3),
        partialResults: true,
      );
    } else {
      debugPrint('SpeechToText not available');
    }
  }

  Future<void> stopListening() async {
    if (_isListening) {
      await _stt.stop();
      setState(() => _isListening = false);
    }
  }

  @override
  void dispose() {
    _stt.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            _lastWords.isEmpty ? widget.hintText : _lastWords,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: _lastWords.isEmpty ? Colors.grey[600] : Colors.black),
          ),
        ),
        IconButton(
          icon: Icon(_isListening ? Icons.mic : Icons.mic_none, color: _isListening ? Colors.red : null),
          onPressed: _isListening ? stopListening : startListening,
        ),
      ],
    );
  }
}
// Usage example in a screen widget
class SearchScreen extends StatelessWidget {
  void searchProducts(String query) {
    // Implement your search logic here
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Voice Search')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            VoiceInput(
              hintText: 'Tap mic to search',
              onResult: (text) => searchProducts(text), // screen's search function
            ),
            // Add other widgets for your screen here
          ],
        ),
      ),
    );
  }
}
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/services/openai_service.dart';
import '../../data/services/voice_input_service.dart';
import '../../domain/entities/note.dart';
import '../bloc/note_bloc.dart';
import '../bloc/note_event.dart';
import '../bloc/note_state.dart';

class CreateNotePage extends StatefulWidget {
  final String? initialSuggestion;

  const CreateNotePage({super.key, this.initialSuggestion});

  @override
  State<CreateNotePage> createState() => _CreateNotePageState();
}

class _CreateNotePageState extends State<CreateNotePage>
    with TickerProviderStateMixin {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _tagController = TextEditingController();
  final List<String> _tags = [];
  bool _isListening = false;
  bool _isGenerating = false;

  late final VoiceInputService _voiceInputService;
  late final GeminiService _openAIService;
  late AnimationController _voiceAnimationController;
  late AnimationController _waveformController;

  @override
  void initState() {
    super.initState();
    _voiceInputService = context.read<VoiceInputService>();
    _openAIService = context.read<GeminiService>();
    _initializeVoiceInput();

    _voiceAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _waveformController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    // Set initial suggestion if provided
    if (widget.initialSuggestion != null) {
      _titleController.text = widget.initialSuggestion!;
      if (!_tags.contains(widget.initialSuggestion!)) {
        _tags.add(widget.initialSuggestion!);
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _tagController.dispose();
    _voiceAnimationController.dispose();
    _waveformController.dispose();
    super.dispose();
  }

  Future<void> _initializeVoiceInput() async {
    await _voiceInputService.initialize();
  }

  void _addTag() {
    final tag = _tagController.text.trim();
    if (tag.isNotEmpty && !_tags.contains(tag)) {
      setState(() {
        _tags.add(tag);
        _tagController.clear();
      });
    }
  }

  void _removeTag(String tag) {
    setState(() {
      _tags.remove(tag);
    });
  }

  Future<void> _generateTitleAndTags() async {
    final content = _contentController.text;
    if (content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add some content first'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isGenerating = true);

    try {
      final title = await _openAIService.generateTitle(content);
      final suggestedTags = await _openAIService.suggestTags(content);

      setState(() {
        _titleController.text = title;
        _tags.clear();
        _tags.addAll(suggestedTags);
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error generating title and tags: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isGenerating = false);
    }
  }

  void _createNote() async {
    if (_titleController.text.isEmpty || _contentController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in all required fields'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isGenerating = true);

    try {
      final summary =
          await _openAIService.generateSummary(_contentController.text);

      final note = Note(
        id: DateTime.now().toString(),
        title: _titleController.text,
        content: _contentController.text,
        tags: _tags,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        summary: summary,
      );

      if (mounted) {
        context.read<NoteBloc>().add(CreateNoteEvent(note));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error generating summary: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isGenerating = false);
    }
  }

  Future<void> _toggleListening() async {
    if (!_isListening) {
      final success = await _voiceInputService.startListening(
        onResult: (text) {
          setState(() {
            if (_contentController.text.isEmpty) {
              _contentController.text = text;
            } else {
              _contentController.text += ' $text';
            }
          });
        },
        onListeningComplete: () {
          setState(() => _isListening = false);
          _voiceAnimationController.reverse();
          _waveformController.stop();
        },
      );

      if (success) {
        setState(() => _isListening = true);
        _voiceAnimationController.forward();
        _waveformController.repeat();
      }
    } else {
      await _voiceInputService.stopListening();
      setState(() => _isListening = false);
      _voiceAnimationController.reverse();
      _waveformController.stop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Create Note'),
        actions: [
          if (_isGenerating)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0),
                child: CircularProgressIndicator(),
              ),
            )
          else ...[
            IconButton(
              icon: const Icon(Icons.auto_awesome),
              onPressed: _generateTitleAndTags,
              tooltip: 'Generate title and tags',
            ),
            IconButton(
              icon: const Icon(Icons.save),
              onPressed: _createNote,
            ),
          ],
        ],
      ),
      body: BlocListener<NoteBloc, NoteState>(
        listener: (context, state) {
          if (state is NoteCreated) {
            Navigator.pop(context);
          } else if (state is NoteError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildTitleField(),
              const SizedBox(height: 16),
              _buildContentField(),
              const SizedBox(height: 16),
              _buildTagsSection(),
              const SizedBox(height: 24),
              _buildVoiceInputSection(),
            ],
          ),
        ),
      ),
      floatingActionButton: _buildVoiceFab(),
    );
  }

  Widget _buildTitleField() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: _titleController,
        decoration: const InputDecoration(
          labelText: 'Title',
          border: OutlineInputBorder(),
          prefixIcon: Icon(Icons.title),
        ),
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
      ),
    );
  }

  Widget _buildContentField() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: _contentController,
        decoration: const InputDecoration(
          labelText: 'Content',
          border: OutlineInputBorder(),
          prefixIcon: Icon(Icons.note),
        ),
        maxLines: 10,
        style: const TextStyle(height: 1.5),
      ),
    );
  }

  Widget _buildTagsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _tagController,
                  decoration: const InputDecoration(
                    labelText: 'Add Tag',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.tag),
                  ),
                  onSubmitted: (_) => _addTag(),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              decoration: BoxDecoration(
                color: Colors.deepPurple,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.deepPurple.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: IconButton(
                icon: const Icon(Icons.add, color: Colors.white),
                onPressed: _addTag,
              ),
            ),
          ],
        ),
        if (_tags.isNotEmpty) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _tags.map((tag) {
              return Container(
                decoration: BoxDecoration(
                  color: _getTagColor(tag),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: _getTagColor(tag).withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => _removeTag(tag),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            tag,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.close,
                              color: Colors.white, size: 16),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ],
    );
  }

  Widget _buildVoiceInputSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [
            Colors.purple.withOpacity(0.1),
            Colors.blue.withOpacity(0.1),
          ],
        ),
        border: Border.all(color: Colors.purple.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.mic, color: Colors.purple[700]),
              const SizedBox(width: 8),
              Text(
                'Voice Input',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.purple[700],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_isListening) _buildWaveform(),
          const SizedBox(height: 8),
          Text(
            _isListening
                ? 'Listening...'
                : 'Tap the mic button to start voice input',
            style: TextStyle(
              color: Colors.purple[600],
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWaveform() {
    return SizedBox(
      height: 40,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(8, (index) {
          return AnimatedBuilder(
            animation: _waveformController,
            builder: (context, child) {
              final height = _isListening
                  ? (Random().nextDouble() * 30 + 10) *
                      _waveformController.value
                  : 10.0;
              return Container(
                width: 4,
                height: height,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  color: Colors.purple,
                  borderRadius: BorderRadius.circular(2),
                ),
              );
            },
          );
        }),
      ),
    );
  }

  Widget _buildVoiceFab() {
    return AnimatedBuilder(
      animation: _voiceAnimationController,
      builder: (context, child) {
        return Transform.scale(
          scale: 1.0 + (_voiceAnimationController.value * 0.1),
          child: FloatingActionButton(
            onPressed: _isGenerating ? null : _toggleListening,
            backgroundColor: _isListening ? Colors.red : Colors.deepPurple,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Icon(
                _isListening ? Icons.stop : Icons.mic,
                key: ValueKey(_isListening),
              ),
            ),
          ),
        );
      },
    );
  }

  Color _getTagColor(String tag) {
    final colors = [
      Colors.purple,
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.red,
      Colors.teal,
      Colors.indigo,
      Colors.pink,
    ];
    return colors[tag.hashCode % colors.length];
  }
}

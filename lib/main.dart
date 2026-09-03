import 'dart:async';

import 'package:flutter/material.dart';

class _StudySession {
  const _StudySession({required this.topic, required this.duration});

  final String topic;
  final int duration;
}

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Study Sprint',
      theme: ThemeData(
        colorScheme: .fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(title: 'Study Sprint'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  static const int _defaultDuration = 30;
  static const int _dailyGoal = 3;
  static const List<int> _durationOptions = [30, 60, 300];

  Timer? _timer;
  late final TextEditingController _topicController;
  int _selectedDuration = _defaultDuration;
  int _secondsRemaining = _defaultDuration;
  final List<_StudySession> _sessionHistory = [];

  @override
  void initState() {
    super.initState();
    _topicController = TextEditingController(text: 'General Study');
  }

  void _startTimer() {
    if (_timer != null || _secondsRemaining == 0) {
      return;
    }

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_secondsRemaining <= 1) {
        _timer?.cancel();
        _timer = null;
        setState(() {
          _secondsRemaining = 0;
          _sessionHistory.add(
            _StudySession(
              topic: _topicController.text.trim().isEmpty
                  ? 'General Study'
                  : _topicController.text.trim(),
              duration: _selectedDuration,
            ),
          );
        });
      } else {
        setState(() {
          _secondsRemaining--;
        });
      }
    });
    setState(() {});
  }

  void _pauseTimer() {
    _timer?.cancel();
    _timer = null;
    setState(() {});
  }

  void _resetTimer() {
    _timer?.cancel();
    _timer = null;
    setState(() {
      _secondsRemaining = _selectedDuration;
    });
  }

  void _selectDuration(int duration) {
    if (_timer != null) {
      return;
    }

    setState(() {
      _selectedDuration = duration;
      _secondsRemaining = duration;
    });
  }

  String _durationLabel(int duration) {
    if (duration < 60) {
      return '$duration sec';
    }
    return '${duration ~/ 60} min';
  }

  int get _completedSessions => _sessionHistory.length;

  double get _goalProgress {
    if (_completedSessions >= _dailyGoal) {
      return 1.0;
    }
    return _completedSessions / _dailyGoal;
  }

  String get _goalMessage {
    if (_completedSessions == 0) {
      return 'Start your first sprint!';
    }
    if (_completedSessions >= _dailyGoal) {
      return 'Daily goal complete!';
    }

    final remaining = _dailyGoal - _completedSessions;
    final sprintLabel = remaining == 1 ? 'sprint' : 'sprints';
    return '$remaining more $sprintLabel to reach your goal.';
  }

  void _clearHistory() {
    setState(_sessionHistory.clear);
  }

  String get _formattedTime {
    final minutes = _secondsRemaining ~/ 60;
    final seconds = _secondsRemaining % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _timer?.cancel();
    _topicController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                children: [
                  Text(
                    'Focus Timer',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: _topicController,
                    enabled: _timer == null,
                    textInputAction: TextInputAction.done,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      labelText: 'Study topic',
                      prefixIcon: Icon(Icons.menu_book),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Sprint length',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    children: _durationOptions.map((duration) {
                      return ChoiceChip(
                        label: Text(_durationLabel(duration)),
                        selected: _selectedDuration == duration,
                        onSelected: _timer == null
                            ? (_) => _selectDuration(duration)
                            : null,
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    _formattedTime,
                    style: Theme.of(context).textTheme.displayLarge,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Daily goal: $_completedSessions / $_dailyGoal sessions',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: _goalProgress,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  const SizedBox(height: 8),
                  Text(_goalMessage),
                  const SizedBox(height: 32),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 12,
                    children: [
                      ElevatedButton(
                        onPressed: _timer == null && _secondsRemaining > 0
                            ? _startTimer
                            : null,
                        child: const Text('Start'),
                      ),
                      ElevatedButton(
                        onPressed: _timer != null ? _pauseTimer : null,
                        child: const Text('Pause'),
                      ),
                      OutlinedButton(
                        onPressed: _resetTimer,
                        child: const Text('Reset'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Session History',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      if (_sessionHistory.isNotEmpty)
                        TextButton.icon(
                          onPressed: _clearHistory,
                          icon: const Icon(Icons.delete_outline),
                          label: const Text('Clear'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (_sessionHistory.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Text(
                          'Complete a sprint to add it to your history.',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  else
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _sessionHistory.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final sessionIndex = _sessionHistory.length - index - 1;
                        final session = _sessionHistory[sessionIndex];
                        return ListTile(
                          leading: CircleAvatar(
                            child: Text('${sessionIndex + 1}'),
                          ),
                          title: Text(session.topic),
                          subtitle: Text(_durationLabel(session.duration)),
                          trailing: const Icon(Icons.check_circle_outline),
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

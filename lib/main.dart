import 'dart:async';

import 'package:flutter/material.dart';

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

  Timer? _timer;
  int _secondsRemaining = _defaultDuration;
  int _completedSessions = 0;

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
          _completedSessions++;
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
      _secondsRemaining = _defaultDuration;
    });
  }

  String get _formattedTime {
    final minutes = _secondsRemaining ~/ 60;
    final seconds = _secondsRemaining % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Focus Timer',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 24),
              Text(
                _formattedTime,
                style: Theme.of(context).textTheme.displayLarge,
              ),
              const SizedBox(height: 16),
              Text(
                'Completed Sessions: $_completedSessions',
                style: Theme.of(context).textTheme.titleMedium,
              ),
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
            ],
          ),
        ),
      ),
    );
  }
}

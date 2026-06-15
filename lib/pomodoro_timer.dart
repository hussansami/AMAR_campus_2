import 'dart:async';
import 'package:flutter/material.dart';

class PomodoroTimerWidget extends StatefulWidget {
  const PomodoroTimerWidget({super.key});

  @override
  State<PomodoroTimerWidget> createState() => _PomodoroTimerWidgetState();
}

class _PomodoroTimerWidgetState extends State<PomodoroTimerWidget> {
  Timer? _pomodoroTimer;
  int _secondsRemaining = 25 * 60;
  bool _isTimerRunning = false;
  bool _isBreakMode = false;
  String _motivationMessage = "Lock In Mode Active 🔥";

  void _startPomodoro(int minutes, bool isBreak, String msg) {
    _pomodoroTimer?.cancel();
    setState(() {
      _secondsRemaining = minutes * 60;
      _isTimerRunning = true;
      _isBreakMode = isBreak;
      _motivationMessage = msg;
    });
    _pomodoroTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        setState(() {
          _secondsRemaining--;
        });
      } else {
        _pomodoroTimer?.cancel();
        setState(() {
          _isTimerRunning = false;
          _motivationMessage = _isBreakMode
              ? "Well Done! Let's Grind Again 🚀"
              : "Good Job! Take a Chill Pill ☕";
        });
      }
    });
  }

  void _toggleTimer() {
    if (_isTimerRunning) {
      _pomodoroTimer?.cancel();
      setState(() {
        _isTimerRunning = false;
        _motivationMessage = "Timer Paused ⏱️";
      });
    } else {
      _startPomodoro(
        (_secondsRemaining / 60).round(),
        _isBreakMode,
        "Back to Focus!",
      );
    }
  }

  String _formatTime() {
    int minutes = _secondsRemaining ~/ 60;
    int seconds = _secondsRemaining % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _pomodoroTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xff1e1b4b), Color(0xff0f172a)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: const Color(0xff312e81), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: const Color(0xff6366f1).withOpacity(0.15),
            blurRadius: 30,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _motivationMessage,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: Color(0xffa5b4fc),
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 24),

          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 180,
                height: 180,
                child: CircularProgressIndicator(
                  value: _secondsRemaining / (_isBreakMode ? 5 * 60 : 25 * 60),
                  strokeWidth: 8,
                  backgroundColor: Colors.white10,
                  color: const Color(0xff6366f1),
                ),
              ),
              Text(
                _formatTime(),
                style: const TextStyle(
                  fontSize: 44,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),

          const SizedBox(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isTimerRunning
                      ? Colors.deepOrange
                      : const Color(0xff6366f1),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _toggleTimer,
                child: Text(
                  _isTimerRunning ? 'Pause' : 'Start',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(color: Colors.white10),
          const SizedBox(height: 10),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              TextButton(
                onPressed: () =>
                    _startPomodoro(20, false, "20-Min Sprint! Lock In ⚡"),
                child: const Text(
                  '20m Session',
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ),
              TextButton(
                onPressed: () =>
                    _startPomodoro(45, false, "Deep Grind Mode Active 🛠️"),
                child: const Text(
                  '45m Session',
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ),
              TextButton(
                onPressed: () =>
                    _startPomodoro(5, true, "Break Time! Hydrate 🥤"),
                child: const Text(
                  'Break (5m)',
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

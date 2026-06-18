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
        color: Colors.white, // Background set to White
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: Colors.grey.shade200, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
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
              color: Color(0xff6366f1),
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
                  backgroundColor: Colors.grey.shade200,
                  color: const Color(0xff6366f1),
                ),
              ),
              Text(
                _formatTime(),
                style: const TextStyle(
                  fontSize: 44,
                  fontWeight: FontWeight.w900,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _isTimerRunning
                  ? Colors.deepOrange
                  : const Color(0xff6366f1),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: _toggleTimer,
            child: Text(_isTimerRunning ? 'Pause' : 'Start'),
          ),
          const SizedBox(height: 20),
          const Divider(color: Colors.black12),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            children: [
              TextButton(
                onPressed: () => _startPomodoro(20, false, "20-Min Sprint!"),
                child: const Text(
                  '20m Session',
                  style: TextStyle(color: Colors.black54),
                ),
              ),
              TextButton(
                onPressed: () => _startPomodoro(45, false, "Deep Grind Mode!"),
                child: const Text(
                  '45m Session',
                  style: TextStyle(color: Colors.black54),
                ),
              ),
              TextButton(
                onPressed: () => _startPomodoro(5, true, "Break Time!"),
                child: const Text(
                  'Break (5m)',
                  style: TextStyle(color: Colors.black54),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

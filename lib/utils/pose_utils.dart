import 'dart:math';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

/// ===============================
/// MAIN ENTRY FUNCTION
/// ===============================
PostureResult evaluatePosture(Pose pose) {
  double score = 100;
  List<String> feedback = [];

  final head = _headForward(pose);
  final shoulders = _shoulders(pose);
  final spine = _spine(pose);
  final balance = _balance(pose);

  score -= head.penalty;
  score -= shoulders.penalty;
  score -= spine.penalty;
  score -= balance.penalty;

  feedback.addAll(head.feedback);
  feedback.addAll(shoulders.feedback);
  feedback.addAll(spine.feedback);
  feedback.addAll(balance.feedback);

  final state = _classifyState(score, head, spine);

  if (feedback.isEmpty) {
    feedback.add("Excellent posture 👍");
  }

  return PostureResult(
    _clamp(score),
    state,
    feedback.join(". "),
  );
}

/// ===============================
/// POSTURE STATE MODEL
/// ===============================
class PostureResult {
  final double score;
  final String state;
  final String feedback;

  PostureResult(this.score, this.state, this.feedback);
}

/// ===============================
/// 1. HEAD POSTURE (Forward head detection)
/// ===============================
_Part _headForward(Pose pose) {
  final nose = pose.landmarks[PoseLandmarkType.nose];
  final ls = pose.landmarks[PoseLandmarkType.leftShoulder];
  final rs = pose.landmarks[PoseLandmarkType.rightShoulder];

  if (nose == null || ls == null || rs == null) {
    return _Part(0, []);
  }

  final midX = (ls.x + rs.x) / 2;
  final forward = (nose.x - midX).abs();

  if (forward > 45) {
    return _Part(20, ["Head too forward"]);
  } else if (forward > 25) {
    return _Part(10, ["Slight forward neck posture"]);
  }

  return _Part(2, []);
}

/// ===============================
/// 2. SHOULDER ALIGNMENT
/// ===============================
_Part _shoulders(Pose pose) {
  final l = pose.landmarks[PoseLandmarkType.leftShoulder];
  final r = pose.landmarks[PoseLandmarkType.rightShoulder];

  if (l == null || r == null) return _Part(0, []);

  final diff = (l.y - r.y).abs();

  if (diff > 35) {
    return _Part(20, ["Shoulders heavily uneven"]);
  } else if (diff > 15) {
    return _Part(8, ["Minor shoulder imbalance"]);
  }

  return _Part(2, []);
}

/// ===============================
/// 3. SPINE / SLouch DETECTION
/// ===============================
_Part _spine(Pose pose) {
  final shoulder = pose.landmarks[PoseLandmarkType.leftShoulder];
  final hip = pose.landmarks[PoseLandmarkType.leftHip];

  if (shoulder == null || hip == null) return _Part(0, []);

  final dx = (shoulder.x - hip.x).abs();
  final dy = (shoulder.y - hip.y).abs();

  final ratio = dx / (dy + 1);

  if (ratio > 0.6) {
    return _Part(25, ["Strong slouch detected"]);
  } else if (ratio > 0.35) {
    return _Part(10, ["Mild slouch"]);
  }

  return _Part(2, []);
}

/// ===============================
/// 4. BODY BALANCE (symmetry check)
/// ===============================
_Part _balance(Pose pose) {
  final ls = pose.landmarks[PoseLandmarkType.leftShoulder];
  final rs = pose.landmarks[PoseLandmarkType.rightShoulder];
  final lh = pose.landmarks[PoseLandmarkType.leftHip];
  final rh = pose.landmarks[PoseLandmarkType.rightHip];

  if (ls == null || rs == null || lh == null || rh == null) {
    return _Part(0, []);
  }

  final imbalance =
      (ls.x - rs.x).abs() + (lh.x - rh.x).abs();

  if (imbalance > 70) {
    return _Part(20, ["Body heavily tilted"]);
  } else if (imbalance > 35) {
    return _Part(10, ["Slight body imbalance"]);
  }

  return _Part(2, []);
}

/// ===============================
/// STATE CLASSIFIER (IMPORTANT - NOW INCLUDED PROPERLY)
/// ===============================
String _classifyState(double score, _Part head, _Part spine) {
  if (score > 85) return "Excellent";

  if (spine.penalty > 20) return "Slouching";
  if (head.penalty > 15) return "Forward Head Posture";

  if (score > 70) return "Good";
  if (score > 50) return "Average";

  return "Poor Posture";
}

/// ===============================
/// INTERNAL HELPER
/// ===============================
class _Part {
  final double penalty;
  final List<String> feedback;

  _Part(this.penalty, this.feedback);
}

double _clamp(double v) => v.clamp(0, 100);
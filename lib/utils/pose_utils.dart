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

double _calculateAngle(
    PoseLandmark first,
    PoseLandmark middle,
    PoseLandmark last,
    ) {
  final radians = atan2(
    last.y - middle.y,
    last.x - middle.x,
  ) -
      atan2(
        first.y - middle.y,
        first.x - middle.x,
      );

  var angle = radians * 180 / pi;

  angle = angle.abs();

  if (angle > 180) {
    angle = 360 - angle;
  }

  return angle;
}
/// ===============================
/// VRIKSHASANA - TREE POSE
/// ===============================
PostureResult _evaluateVrikshasana(Pose pose) {
  List<String> feedback = [];
  double score = 100;

  final leftHip =
  pose.landmarks[PoseLandmarkType.leftHip];

  final rightHip =
  pose.landmarks[PoseLandmarkType.rightHip];

  final leftKnee =
  pose.landmarks[PoseLandmarkType.leftKnee];

  final rightKnee =
  pose.landmarks[PoseLandmarkType.rightKnee];

  final leftAnkle =
  pose.landmarks[PoseLandmarkType.leftAnkle];

  final rightAnkle =
  pose.landmarks[PoseLandmarkType.rightAnkle];

  final leftShoulder =
  pose.landmarks[PoseLandmarkType.leftShoulder];

  final rightShoulder =
  pose.landmarks[PoseLandmarkType.rightShoulder];

  if (leftHip == null ||
      rightHip == null ||
      leftKnee == null ||
      rightKnee == null ||
      leftAnkle == null ||
      rightAnkle == null ||
      leftShoulder == null ||
      rightShoulder == null) {
    return PostureResult(
      0,
      "Unable to Evaluate",
      "Ensure your full body is clearly visible.",
    );
  }

  // --------------------------------
  // 1. Detect which leg is raised
  // --------------------------------

  final leftLegHeight =
  (leftKnee.y - leftHip.y).abs();

  final rightLegHeight =
  (rightKnee.y - rightHip.y).abs();

  final leftKneeRaised =
      leftKnee.y < leftHip.y;

  final rightKneeRaised =
      rightKnee.y < rightHip.y;

  if (!leftKneeRaised && !rightKneeRaised) {
    score -= 25;
    feedback.add(
      "Raise one leg and place the foot against the supporting leg",
    );
  }

  // --------------------------------
  // 2. Check knee bending
  // --------------------------------

  if (leftKneeRaised) {
    final leftKneeAngle = _calculateAngle(
      leftHip,
      leftKnee,
      leftAnkle,
    );

    if (leftKneeAngle > 100) {
      score -= 15;
      feedback.add(
        "Bend your raised knee more",
      );
    }
  }

  if (rightKneeRaised) {
    final rightKneeAngle = _calculateAngle(
      rightHip,
      rightKnee,
      rightAnkle,
    );

    if (rightKneeAngle > 100) {
      score -= 15;
      feedback.add(
        "Bend your raised knee more",
      );
    }
  }

  // --------------------------------
  // 3. Shoulder alignment
  // --------------------------------

  final shoulderDifference =
  (leftShoulder.y - rightShoulder.y).abs();

  if (shoulderDifference > 25) {
    score -= 15;
    feedback.add(
      "Keep both shoulders level",
    );
  }

  // --------------------------------
  // 4. Hip alignment
  // --------------------------------

  final hipDifference =
  (leftHip.y - rightHip.y).abs();

  if (hipDifference > 30) {
    score -= 10;
    feedback.add(
      "Keep your hips balanced",
    );
  }

  // --------------------------------
  // Final result
  // --------------------------------

  score = _clamp(score);

  if (feedback.isEmpty) {
    feedback.add(
      "Excellent Vrikshasana posture",
    );
  }

  String state;

  if (score >= 85) {
    state = "Excellent";
  } else if (score >= 70) {
    state = "Good";
  } else if (score >= 50) {
    state = "Average";
  } else {
    state = "Needs Improvement";
  }

  return PostureResult(
    score,
    state,
    feedback.join(". "),
  );
}

/// ===============================
/// TADASANA - MOUNTAIN POSE
/// ===============================
PostureResult _evaluateTadasana(Pose pose) {
  double score = 100;
  final feedback = <String>[];

  final nose = pose.landmarks[PoseLandmarkType.nose];
  final ls = pose.landmarks[PoseLandmarkType.leftShoulder];
  final rs = pose.landmarks[PoseLandmarkType.rightShoulder];
  final lh = pose.landmarks[PoseLandmarkType.leftHip];
  final rh = pose.landmarks[PoseLandmarkType.rightHip];
  final lk = pose.landmarks[PoseLandmarkType.leftKnee];
  final rk = pose.landmarks[PoseLandmarkType.rightKnee];
  final la = pose.landmarks[PoseLandmarkType.leftAnkle];
  final ra = pose.landmarks[PoseLandmarkType.rightAnkle];

  if (nose == null ||
      ls == null ||
      rs == null ||
      lh == null ||
      rh == null ||
      lk == null ||
      rk == null ||
      la == null ||
      ra == null) {
    return PostureResult(
      0,
      "Unable to Evaluate",
      "Ensure your full body is clearly visible.",
    );
  }

  // Head should remain approximately centered between shoulders.
  final shoulderCenterX = (ls.x + rs.x) / 2;
  final headOffset = (nose.x - shoulderCenterX).abs();

  if (headOffset > 45) {
    score -= 20;
    feedback.add("Keep your head centered");
  } else if (headOffset > 25) {
    score -= 10;
    feedback.add("Align your head with your shoulders");
  }

  // Shoulders should be level.
  final shoulderDiff = (ls.y - rs.y).abs();

  if (shoulderDiff > 30) {
    score -= 15;
    feedback.add("Keep both shoulders level");
  } else if (shoulderDiff > 15) {
    score -= 7;
    feedback.add("Slightly level your shoulders");
  }

  // Hips should be level.
  final hipDiff = (lh.y - rh.y).abs();

  if (hipDiff > 30) {
    score -= 15;
    feedback.add("Keep your hips level");
  } else if (hipDiff > 15) {
    score -= 7;
    feedback.add("Maintain balanced hips");
  }

  // Knees should remain mostly straight.
  final leftKneeAngle = _calculateAngle(lh, lk, la);
  final rightKneeAngle = _calculateAngle(rh, rk, ra);

  if (leftKneeAngle < 155) {
    score -= 15;
    feedback.add("Straighten your left knee");
  }

  if (rightKneeAngle < 155) {
    score -= 15;
    feedback.add("Straighten your right knee");
  }

  // Ankles should be reasonably aligned.
  final ankleDiff = (la.y - ra.y).abs();

  if (ankleDiff > 25) {
    score -= 10;
    feedback.add("Distribute your weight evenly");
  }

  score = _clamp(score);

  if (feedback.isEmpty) {
    feedback.add("Excellent Tadasana posture");
  }

  return PostureResult(
    score,
    _yogaState(score),
    feedback.join(". "),
  );
}

/// ===============================
/// BHUJANGASANA - COBRA POSE
/// ===============================
PostureResult _evaluateBhujangasana(Pose pose) {
  double score = 100;
  final feedback = <String>[];

  final nose = pose.landmarks[PoseLandmarkType.nose];
  final ls = pose.landmarks[PoseLandmarkType.leftShoulder];
  final rs = pose.landmarks[PoseLandmarkType.rightShoulder];
  final le = pose.landmarks[PoseLandmarkType.leftElbow];
  final re = pose.landmarks[PoseLandmarkType.rightElbow];
  final lw = pose.landmarks[PoseLandmarkType.leftWrist];
  final rw = pose.landmarks[PoseLandmarkType.rightWrist];
  final lh = pose.landmarks[PoseLandmarkType.leftHip];
  final rh = pose.landmarks[PoseLandmarkType.rightHip];

  if (nose == null ||
      ls == null ||
      rs == null ||
      le == null ||
      re == null ||
      lw == null ||
      rw == null ||
      lh == null ||
      rh == null) {
    return PostureResult(
      0,
      "Unable to Evaluate",
      "Ensure your complete body and both arms are visible.",
    );
  }

  // Shoulders should be reasonably level.
  final shoulderDiff = (ls.y - rs.y).abs();

  if (shoulderDiff > 35) {
    score -= 15;
    feedback.add("Keep your shoulders balanced");
  }

  // Elbows should remain somewhat bent.
  final leftElbow = _calculateAngle(ls, le, lw);
  final rightElbow = _calculateAngle(rs, re, rw);

  if (leftElbow > 165) {
    score -= 10;
    feedback.add("Avoid locking your left elbow");
  }

  if (rightElbow > 165) {
    score -= 10;
    feedback.add("Avoid locking your right elbow");
  }

  // Hands should be approximately below shoulders.
  final leftHandShoulderOffset =
      (lw.x - ls.x).abs() + (lw.y - ls.y).abs();

  final rightHandShoulderOffset =
      (rw.x - rs.x).abs() + (rw.y - rs.y).abs();

  if (leftHandShoulderOffset > 180) {
    score -= 10;
    feedback.add("Keep your left hand closer to your shoulder");
  }

  if (rightHandShoulderOffset > 180) {
    score -= 10;
    feedback.add("Keep your right hand closer to your shoulder");
  }

  // Head should be raised relative to hips.
  if (nose.y > lh.y && nose.y > rh.y) {
    score -= 15;
    feedback.add("Lift your chest and head");
  }

  // Hips should remain reasonably centered.
  final hipDiff = (lh.y - rh.y).abs();

  if (hipDiff > 35) {
    score -= 10;
    feedback.add("Keep your hips balanced");
  }

  score = _clamp(score);

  if (feedback.isEmpty) {
    feedback.add("Excellent Bhujangasana posture");
  }

  return PostureResult(
    score,
    _yogaState(score),
    feedback.join(". "),
  );
}

/// ===============================
/// TRIKONASANA - TRIANGLE POSE
/// ===============================
PostureResult _evaluateTrikonasana(Pose pose) {
  double score = 100;
  final feedback = <String>[];

  final ls = pose.landmarks[PoseLandmarkType.leftShoulder];
  final rs = pose.landmarks[PoseLandmarkType.rightShoulder];
  final le = pose.landmarks[PoseLandmarkType.leftElbow];
  final re = pose.landmarks[PoseLandmarkType.rightElbow];
  final lw = pose.landmarks[PoseLandmarkType.leftWrist];
  final rw = pose.landmarks[PoseLandmarkType.rightWrist];
  final lh = pose.landmarks[PoseLandmarkType.leftHip];
  final rh = pose.landmarks[PoseLandmarkType.rightHip];
  final lk = pose.landmarks[PoseLandmarkType.leftKnee];
  final rk = pose.landmarks[PoseLandmarkType.rightKnee];
  final la = pose.landmarks[PoseLandmarkType.leftAnkle];
  final ra = pose.landmarks[PoseLandmarkType.rightAnkle];

  if (ls == null ||
      rs == null ||
      le == null ||
      re == null ||
      lw == null ||
      rw == null ||
      lh == null ||
      rh == null ||
      lk == null ||
      rk == null ||
      la == null ||
      ra == null) {
    return PostureResult(
      0,
      "Unable to Evaluate",
      "Ensure your full body and both arms are visible.",
    );
  }

  // Legs should be reasonably extended.
  final leftKnee = _calculateAngle(lh, lk, la);
  final rightKnee = _calculateAngle(rh, rk, ra);

  if (leftKnee < 150) {
    score -= 12;
    feedback.add("Straighten your left leg");
  }

  if (rightKnee < 150) {
    score -= 12;
    feedback.add("Straighten your right leg");
  }

  // Arms should be extended.
  final leftElbow = _calculateAngle(ls, le, lw);
  final rightElbow = _calculateAngle(rs, re, rw);

  if (leftElbow < 145) {
    score -= 10;
    feedback.add("Extend your left arm");
  }

  if (rightElbow < 145) {
    score -= 10;
    feedback.add("Extend your right arm");
  }

  // Shoulder line should be reasonably controlled.
  final shoulderDiff = (ls.y - rs.y).abs();

  if (shoulderDiff > 60) {
    score -= 10;
    feedback.add("Improve upper-body alignment");
  }

  // Hips should not be extremely uneven.
  final hipDiff = (lh.y - rh.y).abs();

  if (hipDiff > 70) {
    score -= 10;
    feedback.add("Maintain better hip alignment");
  }

  // Feet should be separated.
  final footDistance = sqrt(
    pow(la.x - ra.x, 2) +
        pow(la.y - ra.y, 2),
  );

  if (footDistance < 120) {
    score -= 15;
    feedback.add("Increase the distance between your feet");
  }

  score = _clamp(score);

  if (feedback.isEmpty) {
    feedback.add("Excellent Trikonasana posture");
  }

  return PostureResult(
    score,
    _yogaState(score),
    feedback.join(". "),
  );
}

/// ===============================
/// VAJRASANA - THUNDERBOLT POSE
/// ===============================
PostureResult _evaluateVajrasana(Pose pose) {
  double score = 100;
  final feedback = <String>[];

  final ls = pose.landmarks[PoseLandmarkType.leftShoulder];
  final rs = pose.landmarks[PoseLandmarkType.rightShoulder];
  final lh = pose.landmarks[PoseLandmarkType.leftHip];
  final rh = pose.landmarks[PoseLandmarkType.rightHip];
  final lk = pose.landmarks[PoseLandmarkType.leftKnee];
  final rk = pose.landmarks[PoseLandmarkType.rightKnee];
  final la = pose.landmarks[PoseLandmarkType.leftAnkle];
  final ra = pose.landmarks[PoseLandmarkType.rightAnkle];

  if (ls == null ||
      rs == null ||
      lh == null ||
      rh == null ||
      lk == null ||
      rk == null ||
      la == null ||
      ra == null) {
    return PostureResult(
      0,
      "Unable to Evaluate",
      "Ensure your upper and lower body are visible.",
    );
  }

  // Knees should be strongly bent.
  final leftKnee = _calculateAngle(lh, lk, la);
  final rightKnee = _calculateAngle(rh, rk, ra);

  if (leftKnee > 120) {
    score -= 15;
    feedback.add("Bend your left knee more");
  }

  if (rightKnee > 120) {
    score -= 15;
    feedback.add("Bend your right knee more");
  }

  // Shoulders should be level.
  final shoulderDiff = (ls.y - rs.y).abs();

  if (shoulderDiff > 25) {
    score -= 15;
    feedback.add("Keep your shoulders level");
  }

  // Hips should be balanced.
  final hipDiff = (lh.y - rh.y).abs();

  if (hipDiff > 30) {
    score -= 10;
    feedback.add("Keep your hips balanced");
  }

  // Ankle positions should be reasonably close.
  final ankleDistance = sqrt(
    pow(la.x - ra.x, 2) +
        pow(la.y - ra.y, 2),
  );

  if (ankleDistance > 150) {
    score -= 10;
    feedback.add("Keep your lower legs aligned");
  }

  score = _clamp(score);

  if (feedback.isEmpty) {
    feedback.add("Excellent Vajrasana posture");
  }

  return PostureResult(
    score,
    _yogaState(score),
    feedback.join(". "),
  );
}

/// ===============================
/// SETU BANDHASANA - BRIDGE POSE
/// ===============================
PostureResult _evaluateSetuBandhasana(Pose pose) {
  double score = 100;
  final feedback = <String>[];

  final ls = pose.landmarks[PoseLandmarkType.leftShoulder];
  final rs = pose.landmarks[PoseLandmarkType.rightShoulder];
  final lh = pose.landmarks[PoseLandmarkType.leftHip];
  final rh = pose.landmarks[PoseLandmarkType.rightHip];
  final lk = pose.landmarks[PoseLandmarkType.leftKnee];
  final rk = pose.landmarks[PoseLandmarkType.rightKnee];
  final la = pose.landmarks[PoseLandmarkType.leftAnkle];
  final ra = pose.landmarks[PoseLandmarkType.rightAnkle];

  if (ls == null ||
      rs == null ||
      lh == null ||
      rh == null ||
      lk == null ||
      rk == null ||
      la == null ||
      ra == null) {
    return PostureResult(
      0,
      "Unable to Evaluate",
      "Ensure your complete body is visible.",
    );
  }

  // Knees should be bent.
  final leftKnee = _calculateAngle(lh, lk, la);
  final rightKnee = _calculateAngle(rh, rk, ra);

  if (leftKnee < 70 || leftKnee > 130) {
    score -= 15;
    feedback.add("Adjust your left knee bend");
  }

  if (rightKnee < 70 || rightKnee > 130) {
    score -= 15;
    feedback.add("Adjust your right knee bend");
  }

  // Hips should be raised relative to shoulders.
  final shoulderY = (ls.y + rs.y) / 2;
  final hipY = (lh.y + rh.y) / 2;

  if (hipY > shoulderY + 80) {
    score -= 20;
    feedback.add("Lift your hips higher");
  } else if (hipY > shoulderY + 40) {
    score -= 10;
    feedback.add("Raise your pelvis slightly");
  }

  // Both hips should remain aligned.
  final hipDiff = (lh.y - rh.y).abs();

  if (hipDiff > 35) {
    score -= 10;
    feedback.add("Keep your hips level");
  }

  // Ankles should remain reasonably aligned.
  final ankleDiff = (la.x - ra.x).abs();

  if (ankleDiff > 100) {
    score -= 10;
    feedback.add("Keep both feet balanced");
  }

  score = _clamp(score);

  if (feedback.isEmpty) {
    feedback.add("Excellent Setu Bandhasana posture");
  }

  return PostureResult(
    score,
    _yogaState(score),
    feedback.join(". "),
  );
}

/// ===============================
/// BALASANA - CHILD'S POSE
/// ===============================
PostureResult _evaluateBalasana(Pose pose) {
  double score = 100;
  final feedback = <String>[];

  final nose = pose.landmarks[PoseLandmarkType.nose];
  final ls = pose.landmarks[PoseLandmarkType.leftShoulder];
  final rs = pose.landmarks[PoseLandmarkType.rightShoulder];
  final lh = pose.landmarks[PoseLandmarkType.leftHip];
  final rh = pose.landmarks[PoseLandmarkType.rightHip];
  final lk = pose.landmarks[PoseLandmarkType.leftKnee];
  final rk = pose.landmarks[PoseLandmarkType.rightKnee];
  final la = pose.landmarks[PoseLandmarkType.leftAnkle];
  final ra = pose.landmarks[PoseLandmarkType.rightAnkle];

  if (nose == null ||
      ls == null ||
      rs == null ||
      lh == null ||
      rh == null ||
      lk == null ||
      rk == null ||
      la == null ||
      ra == null) {
    return PostureResult(
      0,
      "Unable to Evaluate",
      "Ensure your full body is visible.",
    );
  }

  // Knees should be significantly bent.
  final leftKnee = _calculateAngle(lh, lk, la);
  final rightKnee = _calculateAngle(rh, rk, ra);

  if (leftKnee > 130) {
    score -= 15;
    feedback.add("Bend your left knee more");
  }

  if (rightKnee > 130) {
    score -= 15;
    feedback.add("Bend your right knee more");
  }

  // Torso/head should move toward the knees.
  final hipCenterX = (lh.x + rh.x) / 2;
  final headHipOffset = (nose.x - hipCenterX).abs();

  if (headHipOffset > 200) {
    score -= 15;
    feedback.add("Lower your upper body toward the floor");
  }

  // Shoulders should remain balanced.
  final shoulderDiff = (ls.y - rs.y).abs();

  if (shoulderDiff > 30) {
    score -= 10;
    feedback.add("Keep your shoulders balanced");
  }

  // Hips should remain fairly centered.
  final hipDiff = (lh.y - rh.y).abs();

  if (hipDiff > 40) {
    score -= 10;
    feedback.add("Keep your hips balanced");
  }

  score = _clamp(score);

  if (feedback.isEmpty) {
    feedback.add("Excellent Balasana posture");
  }

  return PostureResult(
    score,
    _yogaState(score),
    feedback.join(". "),
  );
}

/// ===============================
/// UTKATASANA - CHAIR POSE
/// ===============================
PostureResult _evaluateUtkatasana(Pose pose) {
  double score = 100;
  final feedback = <String>[];

  final ls = pose.landmarks[PoseLandmarkType.leftShoulder];
  final rs = pose.landmarks[PoseLandmarkType.rightShoulder];
  final le = pose.landmarks[PoseLandmarkType.leftElbow];
  final re = pose.landmarks[PoseLandmarkType.rightElbow];
  final lw = pose.landmarks[PoseLandmarkType.leftWrist];
  final rw = pose.landmarks[PoseLandmarkType.rightWrist];
  final lh = pose.landmarks[PoseLandmarkType.leftHip];
  final rh = pose.landmarks[PoseLandmarkType.rightHip];
  final lk = pose.landmarks[PoseLandmarkType.leftKnee];
  final rk = pose.landmarks[PoseLandmarkType.rightKnee];
  final la = pose.landmarks[PoseLandmarkType.leftAnkle];
  final ra = pose.landmarks[PoseLandmarkType.rightAnkle];

  if (ls == null ||
      rs == null ||
      le == null ||
      re == null ||
      lw == null ||
      rw == null ||
      lh == null ||
      rh == null ||
      lk == null ||
      rk == null ||
      la == null ||
      ra == null) {
    return PostureResult(
      0,
      "Unable to Evaluate",
      "Ensure your complete body and arms are visible.",
    );
  }

  // Knees should be bent.
  final leftKnee = _calculateAngle(lh, lk, la);
  final rightKnee = _calculateAngle(rh, rk, ra);

  if (leftKnee > 120) {
    score -= 15;
    feedback.add("Bend your left knee more");
  }

  if (rightKnee > 120) {
    score -= 15;
    feedback.add("Bend your right knee more");
  }

  // Arms should be extended upward.
  final leftElbow = _calculateAngle(ls, le, lw);
  final rightElbow = _calculateAngle(rs, re, rw);

  if (leftElbow < 145) {
    score -= 10;
    feedback.add("Extend your left arm");
  }

  if (rightElbow < 145) {
    score -= 10;
    feedback.add("Extend your right arm");
  }

  // Shoulders should remain approximately level.
  final shoulderDiff = (ls.y - rs.y).abs();

  if (shoulderDiff > 35) {
    score -= 10;
    feedback.add("Keep your shoulders level");
  }

  // Hips should stay balanced.
  final hipDiff = (lh.y - rh.y).abs();

  if (hipDiff > 35) {
    score -= 10;
    feedback.add("Keep your hips balanced");
  }

  score = _clamp(score);

  if (feedback.isEmpty) {
    feedback.add("Excellent Utkatasana posture");
  }

  return PostureResult(
    score,
    _yogaState(score),
    feedback.join(". "),
  );
}

/// ===============================
/// PADMASANA - LOTUS POSE
/// ===============================
PostureResult _evaluatePadmasana(Pose pose) {
  double score = 100;
  final feedback = <String>[];

  final nose = pose.landmarks[PoseLandmarkType.nose];
  final ls = pose.landmarks[PoseLandmarkType.leftShoulder];
  final rs = pose.landmarks[PoseLandmarkType.rightShoulder];
  final lh = pose.landmarks[PoseLandmarkType.leftHip];
  final rh = pose.landmarks[PoseLandmarkType.rightHip];
  final lk = pose.landmarks[PoseLandmarkType.leftKnee];
  final rk = pose.landmarks[PoseLandmarkType.rightKnee];
  final la = pose.landmarks[PoseLandmarkType.leftAnkle];
  final ra = pose.landmarks[PoseLandmarkType.rightAnkle];

  if (nose == null ||
      ls == null ||
      rs == null ||
      lh == null ||
      rh == null ||
      lk == null ||
      rk == null ||
      la == null ||
      ra == null) {
    return PostureResult(
      0,
      "Unable to Evaluate",
      "Ensure your full body is visible.",
    );
  }

  // Legs should be deeply flexed.
  final leftKnee = _calculateAngle(lh, lk, la);
  final rightKnee = _calculateAngle(rh, rk, ra);

  if (leftKnee > 110) {
    score -= 15;
    feedback.add("Adjust your left leg position");
  }

  if (rightKnee > 110) {
    score -= 15;
    feedback.add("Adjust your right leg position");
  }

  // Shoulders should be level.
  final shoulderDiff = (ls.y - rs.y).abs();

  if (shoulderDiff > 30) {
    score -= 15;
    feedback.add("Keep your shoulders level");
  }

  // Hips should be balanced.
  final hipDiff = (lh.y - rh.y).abs();

  if (hipDiff > 35) {
    score -= 10;
    feedback.add("Keep your hips balanced");
  }

  // Head should remain centered above torso.
  final shoulderCenterX = (ls.x + rs.x) / 2;
  final headOffset = (nose.x - shoulderCenterX).abs();

  if (headOffset > 45) {
    score -= 15;
    feedback.add("Keep your head centered");
  }

  // Ankle positions should be relatively close to opposite knees/legs.
  final leftKneeAnkleDistance = sqrt(
    pow(la.x - rk.x, 2) +
        pow(la.y - rk.y, 2),
  );

  final rightKneeAnkleDistance = sqrt(
    pow(ra.x - lk.x, 2) +
        pow(ra.y - lk.y, 2),
  );

  if (leftKneeAnkleDistance > 180 &&
      rightKneeAnkleDistance > 180) {
    score -= 10;
    feedback.add("Adjust your crossed-leg position");
  }

  score = _clamp(score);

  if (feedback.isEmpty) {
    feedback.add("Excellent Padmasana posture");
  }

  return PostureResult(
    score,
    _yogaState(score),
    feedback.join(". "),
  );
}

/// ===============================
/// ADHO MUKHA SVANASANA - DOWNWARD DOG
/// ===============================
PostureResult _evaluateAdhoMukhaSvanasana(Pose pose) {
  double score = 100;
  final feedback = <String>[];

  final ls = pose.landmarks[PoseLandmarkType.leftShoulder];
  final rs = pose.landmarks[PoseLandmarkType.rightShoulder];
  final le = pose.landmarks[PoseLandmarkType.leftElbow];
  final re = pose.landmarks[PoseLandmarkType.rightElbow];
  final lw = pose.landmarks[PoseLandmarkType.leftWrist];
  final rw = pose.landmarks[PoseLandmarkType.rightWrist];
  final lh = pose.landmarks[PoseLandmarkType.leftHip];
  final rh = pose.landmarks[PoseLandmarkType.rightHip];
  final lk = pose.landmarks[PoseLandmarkType.leftKnee];
  final rk = pose.landmarks[PoseLandmarkType.rightKnee];
  final la = pose.landmarks[PoseLandmarkType.leftAnkle];
  final ra = pose.landmarks[PoseLandmarkType.rightAnkle];

  if (ls == null ||
      rs == null ||
      le == null ||
      re == null ||
      lw == null ||
      rw == null ||
      lh == null ||
      rh == null ||
      lk == null ||
      rk == null ||
      la == null ||
      ra == null) {
    return PostureResult(
      0,
      "Unable to Evaluate",
      "Ensure your full body and both arms are visible.",
    );
  }

  // Arms should be reasonably extended.
  final leftElbow = _calculateAngle(ls, le, lw);
  final rightElbow = _calculateAngle(rs, re, rw);

  if (leftElbow < 145) {
    score -= 10;
    feedback.add("Straighten your left arm");
  }

  if (rightElbow < 145) {
    score -= 10;
    feedback.add("Straighten your right arm");
  }

  // Legs should be reasonably extended.
  final leftKnee = _calculateAngle(lh, lk, la);
  final rightKnee = _calculateAngle(rh, rk, ra);

  if (leftKnee < 145) {
    score -= 10;
    feedback.add("Straighten your left leg");
  }

  if (rightKnee < 145) {
    score -= 10;
    feedback.add("Straighten your right leg");
  }

  // Hips should be substantially higher than shoulders.
  final shoulderCenterY = (ls.y + rs.y) / 2;
  final hipCenterY = (lh.y + rh.y) / 2;

  if (hipCenterY > shoulderCenterY + 30) {
    score -= 20;
    feedback.add("Lift your hips higher");
  }

  // Shoulders should be reasonably level.
  final shoulderDiff = (ls.y - rs.y).abs();

  if (shoulderDiff > 35) {
    score -= 10;
    feedback.add("Keep your shoulders balanced");
  }

  // Feet should remain grounded and separated.
  final footDistance = sqrt(
    pow(la.x - ra.x, 2) +
        pow(la.y - ra.y, 2),
  );

  if (footDistance < 80) {
    score -= 10;
    feedback.add("Keep your feet comfortably apart");
  }

  score = _clamp(score);

  if (feedback.isEmpty) {
    feedback.add("Excellent Adho Mukha Svanasana posture");
  }

  return PostureResult(
    score,
    _yogaState(score),
    feedback.join(". "),
  );
}

/// ===============================
/// SUKHASANA - EASY POSE
/// ===============================
PostureResult _evaluateSukhasana(Pose pose) {
  double score = 100;
  final feedback = <String>[];

  final nose = pose.landmarks[PoseLandmarkType.nose];
  final ls = pose.landmarks[PoseLandmarkType.leftShoulder];
  final rs = pose.landmarks[PoseLandmarkType.rightShoulder];
  final lh = pose.landmarks[PoseLandmarkType.leftHip];
  final rh = pose.landmarks[PoseLandmarkType.rightHip];
  final lk = pose.landmarks[PoseLandmarkType.leftKnee];
  final rk = pose.landmarks[PoseLandmarkType.rightKnee];

  if (nose == null ||
      ls == null ||
      rs == null ||
      lh == null ||
      rh == null ||
      lk == null ||
      rk == null) {
    return PostureResult(
      0,
      "Unable to Evaluate",
      "Ensure your upper body and legs are clearly visible.",
    );
  }

  final shoulderDiff = (ls.y - rs.y).abs();
  if (shoulderDiff > 30) {
    score -= 15;
    feedback.add("Keep your shoulders level");
  }

  final hipDiff = (lh.y - rh.y).abs();
  if (hipDiff > 35) {
    score -= 10;
    feedback.add("Keep your hips balanced");
  }

  final shoulderCenterX = (ls.x + rs.x) / 2;
  final headOffset = (nose.x - shoulderCenterX).abs();

  if (headOffset > 45) {
    score -= 15;
    feedback.add("Keep your head centered");
  }

  final leftKneeHeight = (lk.y - lh.y).abs();
  final rightKneeHeight = (rk.y - rh.y).abs();

  if (leftKneeHeight < 40 || rightKneeHeight < 40) {
    score -= 10;
    feedback.add("Sit with both knees relaxed and open");
  }

  score = _clamp(score);

  if (feedback.isEmpty) {
    feedback.add("Excellent Sukhasana posture");
  }

  return PostureResult(
    score,
    _yogaState(score),
    feedback.join(". "),
  );
}

/// ===============================
/// SAVASANA - CORPSE POSE
/// ===============================
PostureResult _evaluateSavasana(Pose pose) {
  double score = 100;
  final feedback = <String>[];

  final ls = pose.landmarks[PoseLandmarkType.leftShoulder];
  final rs = pose.landmarks[PoseLandmarkType.rightShoulder];
  final lh = pose.landmarks[PoseLandmarkType.leftHip];
  final rh = pose.landmarks[PoseLandmarkType.rightHip];
  final la = pose.landmarks[PoseLandmarkType.leftAnkle];
  final ra = pose.landmarks[PoseLandmarkType.rightAnkle];

  if (ls == null ||
      rs == null ||
      lh == null ||
      rh == null ||
      la == null ||
      ra == null) {
    return PostureResult(
      0,
      "Unable to Evaluate",
      "Ensure your full body is clearly visible.",
    );
  }

  final shoulderDiff = (ls.y - rs.y).abs();
  if (shoulderDiff > 35) {
    score -= 15;
    feedback.add("Keep both shoulders relaxed and level");
  }

  final hipDiff = (lh.y - rh.y).abs();
  if (hipDiff > 35) {
    score -= 10;
    feedback.add("Keep your hips balanced");
  }

  final ankleDifference = (la.y - ra.y).abs();
  if (ankleDifference > 40) {
    score -= 10;
    feedback.add("Relax and align both legs");
  }

  final legDistance = (la.x - ra.x).abs();
  if (legDistance < 60) {
    score -= 10;
    feedback.add("Allow your legs to relax slightly apart");
  }

  score = _clamp(score);

  if (feedback.isEmpty) {
    feedback.add("Excellent Savasana posture");
  }

  return PostureResult(
    score,
    _yogaState(score),
    feedback.join(". "),
  );
}

/// ===============================
/// NAVASANA - BOAT POSE
/// ===============================
PostureResult _evaluateNavasana(Pose pose) {
  double score = 100;
  final feedback = <String>[];

  final ls = pose.landmarks[PoseLandmarkType.leftShoulder];
  final rs = pose.landmarks[PoseLandmarkType.rightShoulder];
  final lh = pose.landmarks[PoseLandmarkType.leftHip];
  final rh = pose.landmarks[PoseLandmarkType.rightHip];
  final lk = pose.landmarks[PoseLandmarkType.leftKnee];
  final rk = pose.landmarks[PoseLandmarkType.rightKnee];
  final la = pose.landmarks[PoseLandmarkType.leftAnkle];
  final ra = pose.landmarks[PoseLandmarkType.rightAnkle];

  if (ls == null ||
      rs == null ||
      lh == null ||
      rh == null ||
      lk == null ||
      rk == null ||
      la == null ||
      ra == null) {
    return PostureResult(
      0,
      "Unable to Evaluate",
      "Ensure your full body is visible.",
    );
  }

  final leftKnee = _calculateAngle(lh, lk, la);
  final rightKnee = _calculateAngle(rh, rk, ra);

  if (leftKnee > 130) {
    score -= 10;
    feedback.add("Adjust your left leg");
  }

  if (rightKnee > 130) {
    score -= 10;
    feedback.add("Adjust your right leg");
  }

  final shoulderCenterX = (ls.x + rs.x) / 2;
  final hipCenterX = (lh.x + rh.x) / 2;

  if ((shoulderCenterX - hipCenterX).abs() < 20) {
    score -= 10;
    feedback.add("Lean back slightly while keeping your chest lifted");
  }

  final shoulderDiff = (ls.y - rs.y).abs();
  if (shoulderDiff > 35) {
    score -= 10;
    feedback.add("Keep your shoulders balanced");
  }

  final hipDiff = (lh.y - rh.y).abs();
  if (hipDiff > 35) {
    score -= 10;
    feedback.add("Keep your hips stable");
  }

  score = _clamp(score);

  if (feedback.isEmpty) {
    feedback.add("Excellent Navasana posture");
  }

  return PostureResult(
    score,
    _yogaState(score),
    feedback.join(". "),
  );
}

/// ===============================
/// VIRABHADRASANA I - WARRIOR I
/// ===============================
PostureResult _evaluateVirabhadrasanaI(Pose pose) {
  double score = 100;
  final feedback = <String>[];

  final ls = pose.landmarks[PoseLandmarkType.leftShoulder];
  final rs = pose.landmarks[PoseLandmarkType.rightShoulder];
  final le = pose.landmarks[PoseLandmarkType.leftElbow];
  final re = pose.landmarks[PoseLandmarkType.rightElbow];
  final lw = pose.landmarks[PoseLandmarkType.leftWrist];
  final rw = pose.landmarks[PoseLandmarkType.rightWrist];
  final lh = pose.landmarks[PoseLandmarkType.leftHip];
  final rh = pose.landmarks[PoseLandmarkType.rightHip];
  final lk = pose.landmarks[PoseLandmarkType.leftKnee];
  final rk = pose.landmarks[PoseLandmarkType.rightKnee];
  final la = pose.landmarks[PoseLandmarkType.leftAnkle];
  final ra = pose.landmarks[PoseLandmarkType.rightAnkle];

  if (ls == null ||
      rs == null ||
      le == null ||
      re == null ||
      lw == null ||
      rw == null ||
      lh == null ||
      rh == null ||
      lk == null ||
      rk == null ||
      la == null ||
      ra == null) {
    return PostureResult(
      0,
      "Unable to Evaluate",
      "Ensure your full body and arms are visible.",
    );
  }

  final leftKnee = _calculateAngle(lh, lk, la);
  final rightKnee = _calculateAngle(rh, rk, ra);

  final frontKneeBent =
  leftKnee < rightKnee ? leftKnee : rightKnee;

  if (frontKneeBent > 150) {
    score -= 20;
    feedback.add("Bend your front knee");
  }

  final leftElbow = _calculateAngle(ls, le, lw);
  final rightElbow = _calculateAngle(rs, re, rw);

  if (leftElbow < 145) {
    score -= 10;
    feedback.add("Extend your left arm upward");
  }

  if (rightElbow < 145) {
    score -= 10;
    feedback.add("Extend your right arm upward");
  }

  final shoulderDiff = (ls.y - rs.y).abs();
  if (shoulderDiff > 35) {
    score -= 10;
    feedback.add("Keep your shoulders aligned");
  }

  final hipDiff = (lh.y - rh.y).abs();
  if (hipDiff > 50) {
    score -= 10;
    feedback.add("Maintain hip stability");
  }

  score = _clamp(score);

  if (feedback.isEmpty) {
    feedback.add("Excellent Virabhadrasana I posture");
  }

  return PostureResult(
    score,
    _yogaState(score),
    feedback.join(". "),
  );
}

/// ===============================
/// VIRABHADRASANA II - WARRIOR II
/// ===============================
PostureResult _evaluateVirabhadrasanaII(Pose pose) {
  double score = 100;
  final feedback = <String>[];

  final ls = pose.landmarks[PoseLandmarkType.leftShoulder];
  final rs = pose.landmarks[PoseLandmarkType.rightShoulder];
  final le = pose.landmarks[PoseLandmarkType.leftElbow];
  final re = pose.landmarks[PoseLandmarkType.rightElbow];
  final lw = pose.landmarks[PoseLandmarkType.leftWrist];
  final rw = pose.landmarks[PoseLandmarkType.rightWrist];
  final lh = pose.landmarks[PoseLandmarkType.leftHip];
  final rh = pose.landmarks[PoseLandmarkType.rightHip];
  final lk = pose.landmarks[PoseLandmarkType.leftKnee];
  final rk = pose.landmarks[PoseLandmarkType.rightKnee];
  final la = pose.landmarks[PoseLandmarkType.leftAnkle];
  final ra = pose.landmarks[PoseLandmarkType.rightAnkle];

  if (ls == null ||
      rs == null ||
      le == null ||
      re == null ||
      lw == null ||
      rw == null ||
      lh == null ||
      rh == null ||
      lk == null ||
      rk == null ||
      la == null ||
      ra == null) {
    return PostureResult(
      0,
      "Unable to Evaluate",
      "Ensure your full body and arms are visible.",
    );
  }

  final leftKnee = _calculateAngle(lh, lk, la);
  final rightKnee = _calculateAngle(rh, rk, ra);

  if (leftKnee > 125 && rightKnee > 125) {
    score -= 20;
    feedback.add("Bend the front knee more");
  }

  final leftElbow = _calculateAngle(ls, le, lw);
  final rightElbow = _calculateAngle(rs, re, rw);

  if (leftElbow < 145) {
    score -= 10;
    feedback.add("Extend your left arm");
  }

  if (rightElbow < 145) {
    score -= 10;
    feedback.add("Extend your right arm");
  }

  final shoulderDiff = (ls.y - rs.y).abs();
  if (shoulderDiff > 30) {
    score -= 10;
    feedback.add("Keep your shoulders level");
  }

  final feetDistance = sqrt(
    pow(la.x - ra.x, 2) +
        pow(la.y - ra.y, 2),
  );

  if (feetDistance < 120) {
    score -= 15;
    feedback.add("Increase the distance between your feet");
  }

  score = _clamp(score);

  if (feedback.isEmpty) {
    feedback.add("Excellent Virabhadrasana II posture");
  }

  return PostureResult(
    score,
    _yogaState(score),
    feedback.join(". "),
  );
}

/// ===============================
/// GARUDASANA - EAGLE POSE
/// ===============================
PostureResult _evaluateGarudasana(Pose pose) {
  double score = 100;
  final feedback = <String>[];

  final ls = pose.landmarks[PoseLandmarkType.leftShoulder];
  final rs = pose.landmarks[PoseLandmarkType.rightShoulder];
  final le = pose.landmarks[PoseLandmarkType.leftElbow];
  final re = pose.landmarks[PoseLandmarkType.rightElbow];
  final lw = pose.landmarks[PoseLandmarkType.leftWrist];
  final rw = pose.landmarks[PoseLandmarkType.rightWrist];
  final lh = pose.landmarks[PoseLandmarkType.leftHip];
  final rh = pose.landmarks[PoseLandmarkType.rightHip];
  final lk = pose.landmarks[PoseLandmarkType.leftKnee];
  final rk = pose.landmarks[PoseLandmarkType.rightKnee];

  if (ls == null ||
      rs == null ||
      le == null ||
      re == null ||
      lw == null ||
      rw == null ||
      lh == null ||
      rh == null ||
      lk == null ||
      rk == null) {
    return PostureResult(
      0,
      "Unable to Evaluate",
      "Ensure your upper body and legs are visible.",
    );
  }

  final leftKnee =
  _calculateAngle(lh, lk, PoseLandmark(
    type: PoseLandmarkType.leftAnkle,
    x: lh.x,
    y: lh.y,
    z: 0,
    likelihood: 1,
  ));

  final leftElbow = _calculateAngle(ls, le, lw);
  final rightElbow = _calculateAngle(rs, re, rw);

  if (leftElbow > 150 || rightElbow > 150) {
    score -= 15;
    feedback.add("Fold and cross your arms more closely");
  }

  final shoulderDiff = (ls.y - rs.y).abs();
  if (shoulderDiff > 30) {
    score -= 10;
    feedback.add("Keep your shoulders level");
  }

  final hipDiff = (lh.y - rh.y).abs();
  if (hipDiff > 35) {
    score -= 10;
    feedback.add("Keep your hips balanced");
  }

  score = _clamp(score);

  if (feedback.isEmpty) {
    feedback.add("Excellent Garudasana posture");
  }

  return PostureResult(
    score,
    _yogaState(score),
    feedback.join(". "),
  );
}

/// ===============================
/// ARDHA CHANDRASANA - HALF MOON
/// ===============================
PostureResult _evaluateArdhaChandrasana(Pose pose) {
  double score = 100;
  final feedback = <String>[];

  final ls = pose.landmarks[PoseLandmarkType.leftShoulder];
  final rs = pose.landmarks[PoseLandmarkType.rightShoulder];
  final lh = pose.landmarks[PoseLandmarkType.leftHip];
  final rh = pose.landmarks[PoseLandmarkType.rightHip];
  final lk = pose.landmarks[PoseLandmarkType.leftKnee];
  final rk = pose.landmarks[PoseLandmarkType.rightKnee];
  final la = pose.landmarks[PoseLandmarkType.leftAnkle];
  final ra = pose.landmarks[PoseLandmarkType.rightAnkle];
  final lw = pose.landmarks[PoseLandmarkType.leftWrist];
  final rw = pose.landmarks[PoseLandmarkType.rightWrist];

  if (ls == null ||
      rs == null ||
      lh == null ||
      rh == null ||
      lk == null ||
      rk == null ||
      la == null ||
      ra == null ||
      lw == null ||
      rw == null) {
    return PostureResult(
      0,
      "Unable to Evaluate",
      "Ensure your complete body is visible.",
    );
  }

  final feetDistance = sqrt(
    pow(la.x - ra.x, 2) +
        pow(la.y - ra.y, 2),
  );

  if (feetDistance < 150) {
    score -= 15;
    feedback.add("Extend the raised leg away from the body");
  }

  final supportKneeLeft = _calculateAngle(lh, lk, la);
  final supportKneeRight = _calculateAngle(rh, rk, ra);

  if (supportKneeLeft < 140 &&
      supportKneeRight < 140) {
    score -= 10;
    feedback.add("Straighten the supporting leg");
  }

  final shoulderHeightDiff = (ls.y - rs.y).abs();
  if (shoulderHeightDiff > 80) {
    score -= 10;
    feedback.add("Maintain a controlled shoulder position");
  }

  final hipDiff = (lh.y - rh.y).abs();
  if (hipDiff > 90) {
    score -= 10;
    feedback.add("Keep your hips stable");
  }

  score = _clamp(score);

  if (feedback.isEmpty) {
    feedback.add("Excellent Ardha Chandrasana posture");
  }

  return PostureResult(
    score,
    _yogaState(score),
    feedback.join(". "),
  );
}

/// ===============================
/// USTRASANA - CAMEL POSE
/// ===============================
PostureResult _evaluateUstrasana(Pose pose) {
  double score = 100;
  final feedback = <String>[];

  final nose = pose.landmarks[PoseLandmarkType.nose];
  final ls = pose.landmarks[PoseLandmarkType.leftShoulder];
  final rs = pose.landmarks[PoseLandmarkType.rightShoulder];
  final le = pose.landmarks[PoseLandmarkType.leftElbow];
  final re = pose.landmarks[PoseLandmarkType.rightElbow];
  final lw = pose.landmarks[PoseLandmarkType.leftWrist];
  final rw = pose.landmarks[PoseLandmarkType.rightWrist];
  final lh = pose.landmarks[PoseLandmarkType.leftHip];
  final rh = pose.landmarks[PoseLandmarkType.rightHip];
  final lk = pose.landmarks[PoseLandmarkType.leftKnee];
  final rk = pose.landmarks[PoseLandmarkType.rightKnee];

  if (nose == null ||
      ls == null ||
      rs == null ||
      le == null ||
      re == null ||
      lw == null ||
      rw == null ||
      lh == null ||
      rh == null ||
      lk == null ||
      rk == null) {
    return PostureResult(
      0,
      "Unable to Evaluate",
      "Ensure your upper body and knees are visible.",
    );
  }

  final shoulderDiff = (ls.y - rs.y).abs();
  if (shoulderDiff > 35) {
    score -= 10;
    feedback.add("Keep your shoulders balanced");
  }

  final kneeDiff = (lk.y - rk.y).abs();
  if (kneeDiff > 40) {
    score -= 10;
    feedback.add("Keep both knees aligned");
  }

  final leftElbow = _calculateAngle(ls, le, lw);
  final rightElbow = _calculateAngle(rs, re, rw);

  if (leftElbow > 170) {
    score -= 10;
    feedback.add("Adjust your left arm position");
  }

  if (rightElbow > 170) {
    score -= 10;
    feedback.add("Adjust your right arm position");
  }

  // Head should move back relative to the hips in the backbend.
  final headHipDistance =
  (nose.x - ((lh.x + rh.x) / 2)).abs();

  if (headHipDistance < 20) {
    score -= 10;
    feedback.add("Open your chest and maintain the backbend");
  }

  score = _clamp(score);

  if (feedback.isEmpty) {
    feedback.add("Excellent Ustrasana posture");
  }

  return PostureResult(
    score,
    _yogaState(score),
    feedback.join(". "),
  );
}

/// ===============================
/// PHALAKASANA - PLANK POSE
/// ===============================
PostureResult _evaluatePhalakasana(Pose pose) {
  double score = 100;
  final feedback = <String>[];

  final ls = pose.landmarks[PoseLandmarkType.leftShoulder];
  final rs = pose.landmarks[PoseLandmarkType.rightShoulder];
  final lh = pose.landmarks[PoseLandmarkType.leftHip];
  final rh = pose.landmarks[PoseLandmarkType.rightHip];
  final lk = pose.landmarks[PoseLandmarkType.leftKnee];
  final rk = pose.landmarks[PoseLandmarkType.rightKnee];
  final la = pose.landmarks[PoseLandmarkType.leftAnkle];
  final ra = pose.landmarks[PoseLandmarkType.rightAnkle];
  final lw = pose.landmarks[PoseLandmarkType.leftWrist];
  final rw = pose.landmarks[PoseLandmarkType.rightWrist];

  if (ls == null ||
      rs == null ||
      lh == null ||
      rh == null ||
      lk == null ||
      rk == null ||
      la == null ||
      ra == null ||
      lw == null ||
      rw == null) {
    return PostureResult(
      0,
      "Unable to Evaluate",
      "Ensure your full body is visible.",
    );
  }

  // Body should remain relatively straight.
  final shoulderHip =
  ((ls.y + rs.y) / 2 -
      (lh.y + rh.y) / 2)
      .abs();

  if (shoulderHip > 130) {
    score -= 20;
    feedback.add("Keep your body in a straight line");
  }

  final leftKnee = _calculateAngle(lh, lk, la);
  final rightKnee = _calculateAngle(rh, rk, ra);

  if (leftKnee < 150) {
    score -= 10;
    feedback.add("Straighten your left leg");
  }

  if (rightKnee < 150) {
    score -= 10;
    feedback.add("Straighten your right leg");
  }

  final shoulderDiff = (ls.y - rs.y).abs();

  if (shoulderDiff > 30) {
    score -= 10;
    feedback.add("Keep your shoulders level");
  }

  score = _clamp(score);

  if (feedback.isEmpty) {
    feedback.add("Excellent Phalakasana posture");
  }

  return PostureResult(
    score,
    _yogaState(score),
    feedback.join(". "),
  );
}

/// ===============================
/// PASCHIMOTTANASANA - SEATED FORWARD BEND
/// ===============================
PostureResult _evaluatePaschimottanasana(Pose pose) {
  double score = 100;
  final feedback = <String>[];

  final nose = pose.landmarks[PoseLandmarkType.nose];
  final ls = pose.landmarks[PoseLandmarkType.leftShoulder];
  final rs = pose.landmarks[PoseLandmarkType.rightShoulder];
  final lh = pose.landmarks[PoseLandmarkType.leftHip];
  final rh = pose.landmarks[PoseLandmarkType.rightHip];
  final lk = pose.landmarks[PoseLandmarkType.leftKnee];
  final rk = pose.landmarks[PoseLandmarkType.rightKnee];
  final la = pose.landmarks[PoseLandmarkType.leftAnkle];
  final ra = pose.landmarks[PoseLandmarkType.rightAnkle];

  if (nose == null ||
      ls == null ||
      rs == null ||
      lh == null ||
      rh == null ||
      lk == null ||
      rk == null ||
      la == null ||
      ra == null) {
    return PostureResult(
      0,
      "Unable to Evaluate",
      "Ensure your full body is visible.",
    );
  }

  final leftKnee = _calculateAngle(lh, lk, la);
  final rightKnee = _calculateAngle(rh, rk, ra);

  if (leftKnee < 155) {
    score -= 15;
    feedback.add("Straighten your left leg");
  }

  if (rightKnee < 155) {
    score -= 15;
    feedback.add("Straighten your right leg");
  }

  final shoulderCenterX = (ls.x + rs.x) / 2;
  final hipCenterX = (lh.x + rh.x) / 2;

  if ((shoulderCenterX - hipCenterX).abs() < 50) {
    score -= 15;
    feedback.add("Lean your torso forward from the hips");
  }

  final shoulderDiff = (ls.y - rs.y).abs();

  if (shoulderDiff > 35) {
    score -= 10;
    feedback.add("Keep your shoulders relaxed and balanced");
  }

  final ankleDistance = (la.x - ra.x).abs();

  if (ankleDistance > 150) {
    score -= 10;
    feedback.add("Keep your legs aligned");
  }

  score = _clamp(score);

  if (feedback.isEmpty) {
    feedback.add("Excellent Paschimottanasana posture");
  }

  return PostureResult(
    score,
    _yogaState(score),
    feedback.join(". "),
  );
}

String _yogaState(double score) {
  if (score >= 85) {
    return "Excellent";
  }

  if (score >= 70) {
    return "Good";
  }

  if (score >= 50) {
    return "Average";
  }

  return "Needs Improvement";
}

/// ===============================
/// YOGA POSE EVALUATION
/// ===============================
PostureResult evaluateYogaPose(
    Pose pose,
    String selectedPose,
    ) {
  switch (selectedPose.toLowerCase()) {
    case 'tadasana':
      return _evaluateTadasana(pose);

    case 'vrikshasana':
      return _evaluateVrikshasana(pose);

    case 'bhujangasana':
      return _evaluateBhujangasana(pose);

    case 'trikonasana':
      return _evaluateTrikonasana(pose);

    case 'vajrasana':
      return _evaluateVajrasana(pose);

    case 'setu bandhasana':
      return _evaluateSetuBandhasana(pose);

    case 'balasana':
      return _evaluateBalasana(pose);

    case 'utkatasana':
      return _evaluateUtkatasana(pose);

    case 'padmasana':
      return _evaluatePadmasana(pose);

    case 'adho mukha svanasana':
      return _evaluateAdhoMukhaSvanasana(pose);

    case 'sukhasana':
      return _evaluateSukhasana(pose);

    case 'savasana':
      return _evaluateSavasana(pose);

    case 'navasana':
      return _evaluateNavasana(pose);

    case 'virabhadrasana i':
      return _evaluateVirabhadrasanaI(pose);

    case 'virabhadrasana ii':
      return _evaluateVirabhadrasanaII(pose);

    case 'garudasana':
      return _evaluateGarudasana(pose);

    case 'ardha chandrasana':
      return _evaluateArdhaChandrasana(pose);

    case 'ustrasana':
      return _evaluateUstrasana(pose);

    case 'phalakasana':
      return _evaluatePhalakasana(pose);

    case 'paschimottanasana':
      return _evaluatePaschimottanasana(pose);

    default:
      return evaluatePosture(pose);
  }
}

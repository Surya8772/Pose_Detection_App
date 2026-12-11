import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import 'package:image_picker/image_picker.dart';
import 'package:posedetectionapp/utils/pose_utils.dart';
import 'package:posedetectionapp/utils/tts_services.dart';
import 'package:posedetectionapp/utils/pose_painter.dart';
import 'package:posedetectionapp/screens/profile_page.dart';
import 'yoga_poses_page.dart';

class PoseDetectionPage extends StatefulWidget {
  final String? selectedPose;

  const PoseDetectionPage({
    super.key,
    this.selectedPose,
  });

  @override
  State<PoseDetectionPage> createState() =>
      _PoseDetectionPageState();
}

class _PoseDetectionPageState extends State<PoseDetectionPage> {
  late ImagePicker imagePicker;
  File? selectedImage;

  late PoseDetector poseDetector;

  ui.Image? renderedImage;
  List<Pose> poses = [];

  double poseScore = 0;
  String poseFeedback = "";

  bool processing = false;

  @override
  void initState() {
    super.initState();

    imagePicker = ImagePicker();

    poseDetector = PoseDetector(
      options: PoseDetectorOptions(
        model: PoseDetectionModel.accurate,
        mode: PoseDetectionMode.single,
      ),
    );
  }

  @override
  void dispose() {
    poseDetector.close();
    super.dispose();
  }

  Future<void> pickFromCamera() async {
    final pickedFile = await imagePicker.pickImage(source: ImageSource.camera);

    if (pickedFile != null) {
      selectedImage = File(pickedFile.path);
      await processImage();
    }
  }

  Future<void> pickFromGallery() async {
    final pickedFile = await imagePicker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      selectedImage = File(pickedFile.path);
      await processImage();
    }
  }

  Future<void> processImage() async {
    if (selectedImage == null) return;

    setState(() => processing = true);

    try {
      final bytes = await selectedImage!.readAsBytes();
      renderedImage = await decodeImageFromList(bytes);

      final inputImage =
      InputImage.fromFilePath(selectedImage!.path);

      poses = await poseDetector.processImage(inputImage);

      if (poses.isEmpty) {
        poseScore = 0;
        poseFeedback =
        "No Pose Detected. Ensure full body is visible and well lit.";
      } else {
        final result = widget.selectedPose != null
            ? evaluateYogaPose(
          poses.first,
          widget.selectedPose!,
        )
            : evaluatePosture(poses.first);

        poseScore = result.score;
        poseFeedback = result.feedback;

        TTSService.speak(poseFeedback);
      }
    } catch (e) {
      poseScore = 0;
      poseFeedback = "Error processing image";
      debugPrint("Pose error: $e");
    }

    if (!mounted) return;
    setState(() => processing = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,

      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,

        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            setState(() {
              selectedImage = null;
              renderedImage = null;
              poses = [];
              poseScore = 0;
              poseFeedback = "";
            });
          },
        ),

        title: const Text(
          'Pose Detection',
          style: TextStyle(color: Colors.white),
        ),

        actions: [
          IconButton(
            icon: const Icon(Icons.person, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ProfilePage(),
                ),
              );
            },
          ),

          IconButton(
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
            },
            icon: const Icon(Icons.logout, color: Colors.white),
          ),
        ],
      ),

      body: Column(
        children: [
          // Yoga Poses button
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 10,
            ),
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const YogaPosesPage(),
                  ),
                );
              },
              icon: const Icon(Icons.self_improvement),
              label: const Text('Yoga Poses'),
            ),
          ),

          // Selected pose / normal pose detection title
          Padding(
            padding: const EdgeInsets.only(
              top: 4,
              bottom: 8,
            ),
            child: Text(
              widget.selectedPose == null
                  ? 'Pose Detection'
                  : 'Evaluating: ${widget.selectedPose}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          Expanded(
            child: Center(
              child: processing
                  ? const CircularProgressIndicator()
                  : renderedImage != null
                  ? FittedBox(
                child: SizedBox(
                  width: renderedImage!.width.toDouble(),
                  height: renderedImage!.height.toDouble(),
                  child: CustomPaint(
                    painter: PosePainter(
                      renderedImage!,
                      poses,
                    ),
                  ),
                ),
              )
                  : Image.asset(
                'assets/images/bg.jpg',
              ),
            ),
          ),

          if (poseFeedback.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Column(
                children: [
                  Text(
                    'Accuracy: ${poseScore.toStringAsFixed(1)}%',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    poseFeedback,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: poseFeedback.contains('Good')
                          ? Colors.green
                          : poseFeedback.contains('Average')
                          ? Colors.orange
                          : Colors.red,
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),

          Padding(
            padding: const EdgeInsets.only(bottom: 30),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                actionButton(
                  icon: Icons.photo,
                  label: 'Gallery',
                  onTap: pickFromGallery,
                ),
                actionButton(
                  icon: Icons.camera_alt,
                  label: 'Camera',
                  onTap: pickFromCamera,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget actionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(50),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(50),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.black),
            const SizedBox(height: 6),
            Text(
              label,
              style: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
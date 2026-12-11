import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../data/yoga_pose_data.dart';
import '../models/yoga_pose.dart';
import 'posedetectionapp.dart';

class YogaPosesPage extends StatelessWidget {
  const YogaPosesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Yoga Poses'),
        centerTitle: true,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: yogaPoses.length,
        itemBuilder: (context, index) {
          final pose = yogaPoses[index];

          return Card(
            margin: const EdgeInsets.only(bottom: 14),
            elevation: 3,
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: const CircleAvatar(
                radius: 28,
                child: Icon(
                  Icons.self_improvement,
                  size: 30,
                ),
              ),
              title: Text(
                pose.name,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  '${pose.sanskritName}\n'
                      '${pose.difficulty} • ${pose.targetArea}',
                ),
              ),
              trailing: const Icon(
                Icons.arrow_forward_ios,
                size: 18,
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => YogaPoseDetailPage(
                      pose: pose,
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class YogaPoseDetailPage extends StatefulWidget {
  final YogaPose pose;

  const YogaPoseDetailPage({
    super.key,
    required this.pose,
  });

  @override
  State<YogaPoseDetailPage> createState() =>
      _YogaPoseDetailPageState();
}

class _YogaPoseDetailPageState
    extends State<YogaPoseDetailPage> {
  late VideoPlayerController _videoController;

  @override
  void initState() {
    super.initState();

    _videoController = VideoPlayerController.asset(
      widget.pose.videoPath,
    )
      ..initialize().then((_) {
        debugPrint(
          'VIDEO OK: ${widget.pose.videoPath}',
        );

        _videoController.setLooping(true);

        if (mounted) {
          setState(() {});
        }
      }).catchError((error) {
        debugPrint(
          'VIDEO FAILED: ${widget.pose.videoPath}',
        );
        debugPrint(
          'ERROR: $error',
        );
      });
  }

  @override
  void dispose() {
    _videoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.pose.name),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.pose.name,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 4),

            Text(
              widget.pose.sanskritName,
              style: const TextStyle(
                fontSize: 17,
                fontStyle: FontStyle.italic,
              ),
            ),

            const SizedBox(height: 20),

            _buildVideo(),

            const SizedBox(height: 24),

            _infoRow(
              'Difficulty',
              widget.pose.difficulty,
            ),

            _infoRow(
              'Target Area',
              widget.pose.targetArea,
            ),

            const SizedBox(height: 10),

            const Text(
              'Description',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              widget.pose.description,
              style: const TextStyle(
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              'Benefits',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              widget.pose.benefits,
              style: const TextStyle(
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PoseDetectionPage(
                        selectedPose: widget.pose.sanskritName,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.camera_alt),
                label: const Text(
                  'Start Evaluation',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVideo() {
    if (!_videoController.value.isInitialized) {
      return Container(
        height: 220,
        decoration: BoxDecoration(
          color: Colors.black12,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: AspectRatio(
            aspectRatio: _videoController.value.aspectRatio,
            child: VideoPlayer(_videoController),
          ),
        ),

        const SizedBox(height: 10),

        IconButton(
          iconSize: 50,
          onPressed: () {
            setState(() {
              if (_videoController.value.isPlaying) {
                _videoController.pause();
              } else {
                _videoController.play();
              }
            });
          },
          icon: Icon(
            _videoController.value.isPlaying
                ? Icons.pause_circle
                : Icons.play_circle,
          ),
        ),
      ],
    );
  }

  Widget _infoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$title: ',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
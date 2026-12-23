
import 'package:flutter/material.dart';

class CreateScreen extends StatefulWidget {
  const CreateScreen({super.key});

  @override
  State<CreateScreen> createState() => _CreateScreenState();
}

class _CreateScreenState extends State<CreateScreen> {
  final TextEditingController captionController =
      TextEditingController();

  String selectedType = 'Post';

  @override
  void dispose() {
    captionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF090916),
      appBar: AppBar(
        backgroundColor: const Color(0xFF111126),
        elevation: 0,
        title: const Text(
          'Create on LIVORA',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              if (captionController.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Write something first!'),
                  ),
                );
                return;
              }

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
  'Your content is ready. Publishing will be available after server setup.',
),
                ),
              );
            },
            child: const Text(
              'Share',
              style: TextStyle(
                color: Color(0xFFB58AFF),
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Create Something Amazing ✨',
              style: TextStyle(
                color: Colors.white,
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Share your moments with the world.',
              style: TextStyle(
                color: Colors.white54,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 25),

            Row(
              children: [
                _typeButton('Post', Icons.image),
                const SizedBox(width: 10),
                _typeButton('Video', Icons.play_circle),
                const SizedBox(width: 10),
                _typeButton('Story', Icons.auto_awesome),
              ],
            ),

            const SizedBox(height: 25),

            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFF17172D),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: Colors.white12,
                ),
              ),
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 25,
                    backgroundColor: Color(0xFF8055D8),
                    child: Icon(
                      Icons.person,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: captionController,
                    maxLines: 5,
                    style: const TextStyle(
                      color: Colors.white,
                    ),
                    decoration: const InputDecoration(
                      hintText: "What's on your mind?",
                      hintStyle: TextStyle(
                        color: Colors.white38,
                      ),
                      border: InputBorder.none,
                    ),
                  ),
                  const Divider(color: Colors.white12),
                  Row(
                    children: [
                      _mediaButton(
                        Icons.photo_library,
                        'Gallery',
                      ),
                      const SizedBox(width: 20),
                      _mediaButton(
                        Icons.camera_alt,
                        'Camera',
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              'Add to your creation',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            _optionTile(
              Icons.location_on_outlined,
              'Add Location',
              'Share where you are',
            ),
            _optionTile(
              Icons.people_outline,
              'Tag People',
              'Mention your friends',
            ),
            _optionTile(
              Icons.music_note,
              'Add Music',
              'Choose your favorite sound',
            ),
            _optionTile(
              Icons.language,
              'Audience',
              'Choose who can see your post',
            ),
          ],
        ),
      ),
    );
  }

  Widget _typeButton(String type, IconData icon) {
    final bool active = selectedType == type;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedType = type;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 13),
          decoration: BoxDecoration(
            color: active
                ? const Color(0xFF7952D6)
                : const Color(0xFF19192D),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: active
                  ? const Color(0xFFB58AFF)
                  : Colors.white12,
            ),
          ),
          child: Column(
            children: [
              Icon(icon, color: Colors.white),
              const SizedBox(height: 5),
              Text(
                type,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _mediaButton(IconData icon, String title) {
    return Expanded(
      child: TextButton.icon(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('$title feature will be connected soon.'),
            ),
          );
        },
        icon: Icon(icon, color: const Color(0xFFB58AFF)),
        label: Text(
          title,
          style: const TextStyle(color: Colors.white),
        ),
      ),
    );
  }

  Widget _optionTile(
    IconData icon,
    String title,
    String subtitle,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF17172D),
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: const Color(0xFFB58AFF),
        ),
        title: Text(
          title,
          style: const TextStyle(color: Colors.white),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(color: Colors.white54),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          color: Colors.white38,
          size: 16,
        ),
        onTap: () {},
      ),
    );
  }
}

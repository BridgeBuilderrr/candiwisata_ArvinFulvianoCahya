import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:joy/providers/auth_provider.dart';
import 'package:joy/providers/favorite_provider.dart';
import 'package:joy/screens/sign_in_screen.dart';
import 'package:joy/utils/profile_image_storage.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileInfoItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const ProfileInfoItem({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Row(
              children: [
                Icon(icon, color: Colors.deepPurple),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(value, style: const TextStyle(fontSize: 16)),
          ),
        ],
      ),
    );
  }
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const _profileImageKey = 'profile_image_path';

  final ImagePicker _picker = ImagePicker();
  String? _profileImagePath;

  @override
  void initState() {
    super.initState();
    _loadProfileImage();
  }

  Future<void> _loadProfileImage() async {
    final preferences = await SharedPreferences.getInstance();
    final savedPath = preferences.getString(_profileImageKey);
    if (savedPath == null) return;

    if (await profileImageExists(savedPath)) {
      if (mounted) setState(() => _profileImagePath = savedPath);
    } else {
      await preferences.remove(_profileImageKey);
    }
  }

  Future<void> _getImage(ImageSource source) async {
    try {
      final pickedImage = await _picker.pickImage(
        source: source,
        maxWidth: 1200,
        imageQuality: 85,
      );
      if (pickedImage == null) return;

      final savedPath = await persistProfileImage(pickedImage);
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString(_profileImageKey, savedPath);
      if (mounted) setState(() => _profileImagePath = savedPath);
    } catch (error) {
      if (!mounted) return;
      final message = kIsWeb
          ? 'Gambar profil tidak dapat dipilih.'
          : 'Gambar profil gagal disimpan: $error';
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _showPicker() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Image Source',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Gallery'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Camera'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
          ],
        ),
      ),
    );
    if (source != null) await _getImage(source);
  }

  @override
  Widget build(BuildContext context) {
    final favoriteCount = context.watch<FavoriteProvider>().count;
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      body: Stack(
        children: [
          Container(
            height: 200,
            width: double.infinity,
            color: Colors.deepPurple,
          ),
          Column(
            children: [
              Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: EdgeInsets.only(top: 200 - 50),
                  child: Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: Colors.deepPurple,
                            width: 2,
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: CircleAvatar(
                          radius: 50,
                          backgroundImage: _profileImagePath == null
                              ? const AssetImage('images/placeholder_image.png')
                              : profileImageProvider(_profileImagePath!),
                        ),
                      ),
                      if (auth.isSignedIn)
                        IconButton(
                          onPressed: _showPicker,
                          icon: Icon(
                            Icons.camera_alt,
                            color: Colors.deepPurple[50],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              ProfileInfoItem(
                icon: Icons.favorite,
                label: 'Favorit',
                value: favoriteCount > 0 ? '$favoriteCount' : '0',
              ),
              ProfileInfoItem(
                icon: Icons.person,
                label: 'User',
                value: auth.isSignedIn ? auth.username : 'Belum login',
              ),
              ProfileInfoItem(
                icon: Icons.lock,
                label: 'Status',
                value: auth.isSignedIn ? 'Signed In' : 'Signed Out',
              ),
              const SizedBox(height: 20),
              const Divider(color: Colors.deepPurple),
              const SizedBox(height: 20),
              auth.isSignedIn
                  ? TextButton(
                      onPressed: () => context.read<AuthProvider>().signOut(),
                      child: const Text('Sign Out'),
                    )
                  : TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const SignInScreen(),
                          ),
                        );
                      },
                      child: const Text('Sign In'),
                    ),
            ],
          ),
        ],
      ),
    );
  }
}

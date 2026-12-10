import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:joy/providers/auth_provider.dart';
import 'package:joy/providers/favorite_provider.dart';
import 'package:joy/screens/sign_in_screen.dart';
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
          SizedBox(
            width: 130,
            child: Row(
              children: [
                Icon(icon, color: Colors.deepPurple),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 16))),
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
  static const _profileImagePathKey = 'profile_image_path';

  final ImagePicker _imagePicker = ImagePicker();
  String? _profileImagePath;

  @override
  void initState() {
    super.initState();
    _loadProfileImage();
  }

  Future<void> _loadProfileImage() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final imagePath = preferences.getString(_profileImagePathKey);
      if (!mounted) return;
      setState(() => _profileImagePath = imagePath);
    } catch (error) {
      if (!mounted) return;
      _showError('Gagal memuat gambar profil: $error');
    }
  }

  Future<void> _showImageSourcePicker() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Ambil foto dengan kamera'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Pilih dari galeri'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );

    if (source == null || !mounted) return;

    try {
      final image = await _imagePicker.pickImage(source: source);
      if (image == null) return;

      final preferences = await SharedPreferences.getInstance();
      await preferences.setString(_profileImagePathKey, image.path);
      if (!mounted) return;
      setState(() => _profileImagePath = image.path);
    } catch (error) {
      if (!mounted) return;
      _showError('Gagal memilih gambar profil: $error');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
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
                        child: ClipOval(
                          child: SizedBox(
                            width: 100,
                            height: 100,
                            child: _profileImagePath == null
                                ? Image.asset(
                                    'images/placeholder_image.png',
                                    fit: BoxFit.cover,
                                  )
                                : Image.file(
                                    File(_profileImagePath!),
                                    fit: BoxFit.cover,
                                    errorBuilder:
                                        (context, error, stackTrace) =>
                                            Image.asset(
                                              'images/placeholder_image.png',
                                              fit: BoxFit.cover,
                                            ),
                                  ),
                          ),
                        ),
                      ),
                      if (auth.isSignedIn)
                        IconButton(
                          onPressed: _showImageSourcePicker,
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

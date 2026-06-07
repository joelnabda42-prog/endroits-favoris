import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

/// Widget permettant à l'utilisateur de prendre une photo avec la caméra.
/// Affiche un bouton si aucune photo n'est prise, sinon affiche l'aperçu.
class ImagePrise extends StatefulWidget {
  final void Function(File image) onPhotoSelectionnee;

  const ImagePrise({super.key, required this.onPhotoSelectionnee});

  @override
  State<ImagePrise> createState() => _ImagePriseState();
}

class _ImagePriseState extends State<ImagePrise> {
  File? _photoSelectionnee;

  /// Ouvre la caméra et capture une photo.
  Future<void> _prendrePhoto() async {
    final imagePicker = ImagePicker();
    final imageCapturee = await imagePicker.pickImage(
      source: ImageSource.camera,
      maxWidth: 600,
    );

    if (imageCapturee == null) return;

    setState(() {
      _photoSelectionnee = File(imageCapturee.path);
    });

    widget.onPhotoSelectionnee(_photoSelectionnee!);
  }

  @override
  Widget build(BuildContext context) {
    if (_photoSelectionnee == null) {
      return TextButton.icon(
        onPressed: _prendrePhoto,
        icon: const Icon(Icons.camera_alt),
        label: const Text('Prendre une photo'),
      );
    }

    return GestureDetector(
      onTap: _prendrePhoto,
      child: Image.file(
        _photoSelectionnee!,
        width: double.infinity,
        height: 200,
        fit: BoxFit.cover,
      ),
    );
  }
}

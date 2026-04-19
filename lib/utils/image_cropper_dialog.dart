import 'dart:typed_data';

import 'package:crop_your_image/crop_your_image.dart';
import 'package:flutter/material.dart';

class ImageCropperDialog extends StatefulWidget {
  final Uint8List imageBytes;

  const ImageCropperDialog({required this.imageBytes, Key? key}) : super(key: key);

  @override
  _ImageCropperDialogState createState() => _ImageCropperDialogState();
}

class _ImageCropperDialogState extends State<ImageCropperDialog> {
  final CropController _cropController = CropController();
  bool _isCropping = false;

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Dialog(
      insetPadding: const EdgeInsets.all(16), // Add padding to prevent overflow
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: screenHeight * 0.9, // Ensure the dialog doesn't exceed 90% of screen height
          maxWidth: screenWidth * 0.9, // Ensure the dialog doesn't exceed 90% of screen width
        ),
        child: AspectRatio(
          aspectRatio: 1, // Ensure square aspect ratio for the cropper
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Crop(
                      controller: _cropController,
                      image: widget.imageBytes,
                      onCropped: (croppedData) {
                        Navigator.pop(context, croppedData); // Return cropped image
                      },
                    ),
                    if (_isCropping)
                      const Center(
                        child: CircularProgressIndicator(),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context, null); // Cancel cropping
                    },
                    child: const Text("Cancel"),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _isCropping = true;
                      });
                      _cropController.crop();
                    },
                    child: const Text("Crop"),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

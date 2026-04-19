import 'dart:typed_data';

import 'package:crop_your_image/crop_your_image.dart';
import 'package:flutter/material.dart';

class FullScreenImageCropper extends StatefulWidget {
  final Uint8List imageBytes;

  const FullScreenImageCropper({required this.imageBytes, Key? key}) : super(key: key);

  @override
  _FullScreenImageCropperState createState() => _FullScreenImageCropperState();
}

class _FullScreenImageCropperState extends State<FullScreenImageCropper> {
  final CropController _cropController = CropController();
  Uint8List? _croppedData;
  bool _isCropping = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Crop Image"),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () {
            Navigator.pop(context, null); // Close without returning a cropped image
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: () {
              setState(() {
                _isCropping = true;
              });
              _cropController.crop();
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          Crop(
            controller: _cropController,
            image: widget.imageBytes,
            onCropped: (result) {
              // final Uint8List croppedData =
              //     croppedResult.; // Extract the Uint8List from CropSuccess
              // Navigator.pop(context, croppedData); // Return cropped image
              switch (result) {
                case CropSuccess(:final croppedImage):
                  _croppedData = croppedImage;
                  Navigator.pop(context, _croppedData);
                case CropFailure(:final cause):
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: Text('Error'),
                      content: Text('Failed to crop image: ${cause}'),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(context), child: Text('OK')),
                      ],
                    ),
                  );
              }
            },
          ),
          if (_isCropping)
            const Center(
              child: CircularProgressIndicator(),
            ),
        ],
      ),
    );
  }
}

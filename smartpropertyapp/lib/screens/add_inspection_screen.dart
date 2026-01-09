import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import '../database/db_helper.dart';
import '../models/inspection.dart';

class AddInspectionScreen extends StatefulWidget {
  @override
  State<AddInspectionScreen> createState() => _AddInspectionScreenState();
}

class _AddInspectionScreenState extends State<AddInspectionScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController descController = TextEditingController();
  String selectedRating = "Good";
  List<String> imagePaths = [];

  /// Pick multiple images safely
  Future<void> pickImages() async {
    final picker = ImagePicker();
    try {
      final List<XFile>? pickedFiles = await picker.pickMultiImage();
      if (pickedFiles != null && pickedFiles.isNotEmpty) {
        setState(() {
          imagePaths.addAll(pickedFiles.map((file) => file.path));
        });
      } else {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text("No images selected")));
      }
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Error picking images: $e")));
    }
  }

  /// Save inspection to database
  Future<void> saveInspection() async {
    if (nameController.text.isEmpty ||
        descController.text.isEmpty ||
        imagePaths.length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text("Please fill all fields and add at least 3 images")));
      return;
    }

    try {
      // Get current location
      Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);

      final inspection = Inspection(
        propertyName: nameController.text,
        description: descController.text,
        rating: selectedRating,
        latitude: position.latitude,
        longitude: position.longitude,
        dateCreated: DateTime.now().toString(),
        photos: imagePaths,
      );

      await DBHelper().insertInspection(inspection);
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Error saving inspection: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Add Inspection")),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(labelText: "Property Name"),
            ),
            SizedBox(height: 10),
            TextField(
              controller: descController,
              decoration: InputDecoration(labelText: "Description"),
              maxLines: 3,
            ),
            SizedBox(height: 10),
            DropdownButton<String>(
              value: selectedRating,
              onChanged: (value) {
                setState(() {
                  selectedRating = value!;
                });
              },
              items: ["Good", "Average", "Poor"]
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
            ),
            SizedBox(height: 10),
            ElevatedButton(
              onPressed: pickImages,
              child: Text("Pick Images (min 3)"),
            ),
            SizedBox(height: 10),
            imagePaths.isNotEmpty
                ? Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: imagePaths
                        .map((path) => Image.file(
                              File(path),
                              width: 100,
                              height: 100,
                              fit: BoxFit.cover,
                            ))
                        .toList(),
                  )
                : Text("No images selected"),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: saveInspection,
              child: Text("Save Inspection"),
            ),
          ],
        ),
      ),
    );
  }
}
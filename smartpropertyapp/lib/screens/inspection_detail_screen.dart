import 'dart:io';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/inspection.dart';
import '../database/db_helper.dart';

class InspectionDetailScreen extends StatelessWidget {
  final Inspection inspection;
  InspectionDetailScreen(this.inspection);

  void openMap() async {
    final url =
        'https://www.google.com/maps/search/?api=1&query=${inspection.latitude},${inspection.longitude}';
    if (await canLaunch(url)) {
      await launch(url);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(inspection.propertyName)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Description: ${inspection.description}"),
            Text("Rating: ${inspection.rating}"),
            Text("Date: ${inspection.dateCreated}"),
            SizedBox(height: 10),
            Text("Photos:"),
            SizedBox(height: 10),
            inspection.photos.isNotEmpty
                ? Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: inspection.photos
                        .map((path) => Image.file(File(path),
                            width: 100, height: 100, fit: BoxFit.cover))
                        .toList(),
                  )
                : Text("No photos"),
            SizedBox(height: 20),
            ElevatedButton(onPressed: openMap, child: Text("Show Location")),
            ElevatedButton(
                onPressed: () async {
                  await DBHelper().deleteInspection(inspection.id!);
                  Navigator.pop(context);
                },
                child: Text("Delete")),
          ],
        ),
      ),
    );
  }
}

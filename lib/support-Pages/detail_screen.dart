import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class DetailScreen extends StatelessWidget {
  final String docId;
  final String title;
  final String description;
  final String formattedDate;
  final String imageBase64;
  final bool isOwner;

  const DetailScreen({
    super.key,
    required this.docId,
    required this.title,
    required this.description,
    required this.formattedDate,
    required this.imageBase64,
    required this.isOwner,
  });

  Future<void> _showLoadingDialog(
    BuildContext context,
    Future<void> action,
  ) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Center(
        child: Lottie.asset(
          "assets/animations/loading.json",
          width: 150,
          height: 150,
        ),
      ),
    );

    await action;
    if (context.mounted) {
      Navigator.pop(context);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget? imageWidget;
    if (imageBase64.isNotEmpty) {
      try {
        imageWidget = Image.memory(
          base64Decode(imageBase64),
          fit: BoxFit.contain,
        );
      } catch (_) {}
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(205, 255, 0, 0),
        title: const Text("Event Details"),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (imageWidget != null) ...[
                Center(child: imageWidget),
                const SizedBox(height: 20),
              ],

              Text(
                title,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(
                    Icons.calendar_today,
                    size: 16,
                    color: Colors.grey,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    formattedDate,
                    style: const TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                description,
                style: const TextStyle(fontSize: 16, height: 1.5),
              ),
              const SizedBox(height: 30),

              if (isOwner)
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color.fromARGB(205, 255, 0, 0),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        icon: const Icon(Icons.edit, color: Colors.white),
                        label: const Text(
                          "Edit",
                          style: TextStyle(color: Colors.white),
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => EditEventPage(
                                docId: docId,
                                oldTitle: title,
                                oldDescription: description,
                                oldImageBase64: imageBase64,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey.shade300,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        icon: const Icon(Icons.delete, color: Colors.black87),
                        label: const Text(
                          "Delete",
                          style: TextStyle(color: Colors.black87),
                        ),
                        onPressed: () async {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (_) => AlertDialog(
                              title: const Text("Delete Event"),
                              content: const Text(
                                "Are you sure you want to delete this event?",
                              ),
                              actions: [
                                TextButton(
                                  child: const Text("Cancel"),
                                  onPressed: () =>
                                      Navigator.pop(context, false),
                                ),
                                TextButton(
                                  child: const Text(
                                    "Delete",
                                    style: TextStyle(
                                      color: Color.fromARGB(205, 255, 0, 0),
                                    ),
                                  ),
                                  onPressed: () => Navigator.pop(context, true),
                                ),
                              ],
                            ),
                          );

                          if (confirm == true) {
                            await _showLoadingDialog(
                              context,
                              FirebaseFirestore.instance
                                  .collection('events')
                                  .doc(docId)
                                  .delete(),
                            );
                          }
                        },
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class EditEventPage extends StatefulWidget {
  final String docId;
  final String oldTitle;
  final String oldDescription;
  final String oldImageBase64;

  const EditEventPage({
    super.key,
    required this.docId,
    required this.oldTitle,
    required this.oldDescription,
    required this.oldImageBase64,
  });

  @override
  State<EditEventPage> createState() => _EditEventPageState();
}

class _EditEventPageState extends State<EditEventPage> {
  late TextEditingController _titleController;
  late TextEditingController _descController;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.oldTitle);
    _descController = TextEditingController(text: widget.oldDescription);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _updateEvent() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Center(
        child: Lottie.asset(
          "assets/animations/loading.json",
          width: 150,
          height: 150,
        ),
      ),
    );

    await FirebaseFirestore.instance
        .collection('events')
        .doc(widget.docId)
        .update({
          'title': _titleController.text,
          'description': _descController.text,
          'imageBase64': widget.oldImageBase64,
          'updatedAt': DateTime.now(),
        });

    if (mounted) {
      Navigator.pop(context);
      Navigator.pop(context);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Event"),
        backgroundColor: const Color.fromARGB(205, 255, 0, 0),
      ),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: "Title",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: "Description",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color.fromARGB(205, 255, 0, 0),
                padding: const EdgeInsets.symmetric(
                  vertical: 14,
                  horizontal: 30,
                ),
              ),
              icon: const Icon(Icons.save, color: Colors.white),
              label: const Text("Save", style: TextStyle(color: Colors.white)),
              onPressed: _updateEvent,
            ),
          ],
        ),
      ),
    );
  }
}

import 'dart:convert';
import 'dart:io';
import 'package:animations/animations.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:hopeconnect/support-Pages/detail_screen.dart';
import 'package:hopeconnect/support-Pages/manage_event.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';

class NewsEventsPage extends StatefulWidget {
  const NewsEventsPage({super.key});

  @override
  State<NewsEventsPage> createState() => _NewsEventsPageState();
}

class _NewsEventsPageState extends State<NewsEventsPage>
    with SingleTickerProviderStateMixin {
  final String ownerEmail = "farhanijazpro@gmail.com";
  final Stream<QuerySnapshot> _eventsStream = FirebaseFirestore.instance
      .collection('events')
      .orderBy('date', descending: true)
      .snapshots();

  final ImagePicker _picker = ImagePicker();
  User? get _currentUser => FirebaseAuth.instance.currentUser;
  bool get _isOwner => _currentUser?.email == ownerEmail;

  Future<void> _openCreateDialog() async {
    final TextEditingController titleCtrl = TextEditingController();
    final TextEditingController descCtrl = TextEditingController();
    File? pickedImage;
    bool isSending = false;

    await showModal(
      context: context,
      configuration: const FadeScaleTransitionConfiguration(),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setStateDialog) {
            Future<void> pickImage(ImageSource source) async {
              final xfile = await _picker.pickImage(
                source: source,
                imageQuality: 80,
              );
              if (xfile != null) {
                setStateDialog(() => pickedImage = File(xfile.path));
              }
            }

            Future<void> sendEvent() async {
              if (!_isOwner) {
                Navigator.pop(ctx);
                return;
              }

              final title = titleCtrl.text.trim();
              final desc = descCtrl.text.trim();

              if (title.isEmpty && desc.isEmpty && pickedImage == null) return;

              setStateDialog(() => isSending = true);

              String? base64Image;
              if (pickedImage != null) {
                final bytes = await pickedImage!.readAsBytes();
                base64Image = base64Encode(bytes);
              }

              await FirebaseFirestore.instance.collection('events').add({
                'title': title,
                'description': desc,
                'image': base64Image ?? '',
                'date': Timestamp.fromDate(DateTime.now()),
                'ownerEmail': ownerEmail,
                'createdAt': FieldValue.serverTimestamp(),
              });

              Navigator.pop(ctx);
            }

            return Dialog(
              insetPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 40,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      "✨ Create New Event",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: titleCtrl,
                      decoration: InputDecoration(
                        labelText: "Title",
                        filled: true,
                        fillColor: Colors.grey.shade100,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: descCtrl,
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: "Description",
                        filled: true,
                        fillColor: Colors.grey.shade100,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    InkWell(
                      onTap: () {
                        showModalBottomSheet(
                          context: context,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(16),
                            ),
                          ),
                          builder: (_) => SafeArea(
                            child: Wrap(
                              children: [
                                ListTile(
                                  leading: const Icon(Icons.photo_library),
                                  title: const Text('Gallery'),
                                  onTap: () {
                                    Navigator.pop(context);
                                    pickImage(ImageSource.gallery);
                                  },
                                ),
                                ListTile(
                                  leading: const Icon(Icons.camera_alt),
                                  title: const Text('Camera'),
                                  onTap: () {
                                    Navigator.pop(context);
                                    pickImage(ImageSource.camera);
                                  },
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                      child: Container(
                        height: 160,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.grey.shade400),
                        ),
                        child: pickedImage != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: Image.file(
                                  pickedImage!,
                                  fit: BoxFit.cover,
                                ),
                              )
                            : const Center(
                                child: Icon(
                                  Icons.add_a_photo,
                                  size: 40,
                                  color: Colors.grey,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color.fromARGB(205, 255, 0, 0),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(
                          vertical: 14,
                          horizontal: 24,
                        ),
                      ),
                      onPressed: isSending ? null : sendEvent,
                      icon: isSending
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.send, color: Colors.green),
                      label: Text(
                        isSending ? "Posting..." : "Post Event",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildEventCard(Map<String, dynamic> event, String docId, int index) {
    final title = event['title'] ?? 'No Title';
    final description = event['description'] ?? '';
    final Timestamp ts = event['date'] ?? Timestamp.now();
    final date = ts.toDate();
    final formatted = DateFormat('d MMM, yyyy • hh:mm a').format(date);
    final imageBase64 = (event['image'] ?? '') as String;

    Widget? heroImage;
    if (imageBase64.isNotEmpty) {
      try {
        final bytes = base64Decode(imageBase64);
        heroImage = Image.memory(
          bytes,
          width: double.infinity,
          height: 220,
          fit: BoxFit.cover,
        );
      } catch (_) {}
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOut,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: OpenContainer(
        closedElevation: 6,
        openElevation: 10,
        transitionDuration: const Duration(milliseconds: 600),
        closedShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        closedColor: Colors.white,
        openBuilder: (context, open) => DetailScreen(
          docId: docId,
          title: title,
          description: description,
          formattedDate: formatted,
          imageBase64: imageBase64,
          isOwner: _isOwner,
        ),
        closedBuilder: (context, open) => InkWell(
          onTap: open,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (heroImage != null) heroImage,
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          formatted,
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          description.length > 80
                              ? "${description.substring(0, 80)}..."
                              : description,
                          style: const TextStyle(fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "News & Events",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: const Color.fromARGB(205, 255, 0, 0),
        elevation: 6,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        ),
        actions: [
          if (_isOwner)
            IconButton(
              tooltip: "Manage Events",
              icon: const Icon(Icons.dashboard_customize),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ManageEventsPage()),
                );
              },
            ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _eventsStream,
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(
              child: Lottie.asset("assets/animations/error.json", width: 200),
            );
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snap.data!.docs;
          if (docs.isEmpty) {
            return Center(
              child: Lottie.asset("assets/animations/empty.json", width: 220),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 90, top: 8),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final d = docs[index];
              final map = d.data() as Map<String, dynamic>;
              return _buildEventCard(map, d.id, index);
            },
          );
        },
      ),
      floatingActionButton: _isOwner
          ? FloatingActionButton(
              onPressed: _openCreateDialog,
              backgroundColor: Color.fromARGB(205, 255, 0, 0),
              child: const Icon(Icons.add, size: 30),
            )
          : null,
    );
  }
}

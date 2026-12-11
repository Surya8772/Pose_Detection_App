import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final user = FirebaseAuth.instance.currentUser;

  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final heightController = TextEditingController();
  final weightController = TextEditingController();

  String gender = "Male";
  String goal = "Maintain Same Body";

  bool loading = true;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    loadUserData();
  }

  Future<void> loadUserData() async {
    try {
      final currentUser = FirebaseAuth.instance.currentUser;

      debugPrint("LOGGED-IN UID: ${currentUser?.uid}",);
      debugPrint("LOGGED-IN EMAIL: ${currentUser?.email}",);

      if (currentUser == null) {
        debugPrint("❌ No Firebase user is currently logged in.");
        setState(() => loading = false);
        return;
      }

      final doc = await FirebaseFirestore.instance
          .collection("users")
          .doc(currentUser.uid)
          .get();

      debugPrint("DOCUMENT EXISTS: ${doc.exists}");
      debugPrint("PROFILE DATA: ${doc.data()}");

      if (doc.exists) {
        final data = doc.data();

        if (data != null) {
          nameController.text =
              data["name"]?.toString() ?? "";

          phoneController.text =
              data["mobile"]?.toString() ?? "";

          heightController.text =
              data["height_cm"]?.toString() ?? "";

          weightController.text =
              data["weight_kg"]?.toString() ?? "";

          gender =
              data["gender"]?.toString() ?? "Male";

          goal =
              data["goal"]?.toString() ?? "Maintain Same Body";

        }
      }
    } catch (e) {
      debugPrint("❌ ERROR LOADING PROFILE: $e");
    }

    if (mounted) {
      setState(() =>
        loading = false);
    }
  }

  Future<void> saveProfile() async {
    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("User is not logged in"),
        ),
      );
      return;
    }

    setState(() {
      saving = true;
    });

    try {
      await FirebaseFirestore.instance
          .collection("users")
          .doc(currentUser.uid)
          .set(
        {
          "name": nameController.text.trim(),
          "mobile": phoneController.text.trim(),
          "height_cm":
          int.tryParse(heightController.text.trim()) ?? 0,
          "weight_kg":
          int.tryParse(weightController.text.trim()) ?? 0,
          "gender": gender,
          "goal": goal,
          "updatedAt": FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );

      debugPrint("✅ Profile saved successfully");

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Profile updated successfully"),
        ),
      );
    } catch (e) {
      debugPrint("❌ Error saving profile: $e");

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error saving profile: $e"),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          saving = false;
        });
      }
    }
  }

  Future<void> deleteAccount() async {
    try {
      setState(() => saving = true);

      final uid = user!.uid;

      // 1. Delete Firestore data
      await FirebaseFirestore.instance.collection("users").doc(uid).delete();

      // 2. Delete Firebase Auth user
      await user!.delete();

      if (!mounted) return;

      Navigator.of(context).pushNamedAndRemoveUntil(
        "/login",
            (route) => false,
      );
    } on FirebaseAuthException catch (e) {
      setState(() => saving = false);

      if (e.code == "requires-recent-login") {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Please log in again to delete account"),
          ),
        );

        await FirebaseAuth.instance.signOut();

        if (!mounted) return;

        Navigator.of(context).pushNamedAndRemoveUntil(
          "/login",
              (route) => false,
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message ?? "Delete failed")),
        );
      }
    } catch (e) {
      setState(() => saving = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Profile"),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      backgroundColor: Colors.black,

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Icon(Icons.person, size: 80, color: Colors.white),

            const SizedBox(height: 20),

            _buildTextField("Name", nameController),
            _buildTextField("Phone", phoneController),
            _buildTextField("Height (cm)", heightController, isNumber: true),
            _buildTextField("Weight (kg)", weightController, isNumber: true),

            const SizedBox(height: 10),

            _buildDropdown(
              "Gender",
              gender,
              ["Male", "Female", "Other"],
                  (val) => setState(() => gender = val!),
            ),

            _buildDropdown(
              "Goal",
              goal,
              ["Maintain Same Body", "Lose Weight", "Gain Weight"],
                  (val) => setState(() => goal = val!),
            ),

            const SizedBox(height: 25),

            ElevatedButton(
              onPressed: saving ? null : saveProfile,
              child: saving
                  ? const CircularProgressIndicator()
                  : const Text("Save Profile"),
            ),

            const SizedBox(height: 15),

            ElevatedButton(
              onPressed: saving
                  ? null
                  : () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text("Delete Account"),
                    content: const Text(
                      "This action is permanent. Continue?",
                    ),
                    actions: [
                      TextButton(
                        onPressed: () =>
                            Navigator.pop(context, false),
                        child: const Text("Cancel"),
                      ),
                      TextButton(
                        onPressed: () =>
                            Navigator.pop(context, true),
                        child: const Text(
                          "Delete",
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                );

                if (confirm == true) {
                  await deleteAccount();
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text("Delete Account"),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
      String label,
      TextEditingController controller, {
        bool isNumber = false,
      }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextField(
        controller: controller,
        keyboardType:
        isNumber ? TextInputType.number : TextInputType.text,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white70),
          enabledBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: Colors.white30),
          ),
          focusedBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: Colors.white),
          ),
        ),
      ),
    );
  }

  Widget _buildDropdown(
      String label,
      String value,
      List<String> items,
      Function(String?) onChanged,
      ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: DropdownButtonFormField<String>(
        value: items.contains(value) ? value : null,

        style: const TextStyle(color: Colors.white),

        dropdownColor: Colors.black,
        iconEnabledColor: Colors.white,

        items: items
            .map(
              (e) => DropdownMenuItem(
            value: e,
            child: Text(
              e,
              style: const TextStyle(color: Colors.white),
            ),
          ),
        )
            .toList(),

        onChanged: onChanged,

        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white70),
          enabledBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: Colors.white30),
          ),
          focusedBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: Colors.white),
          ),
        ),
      ),
    );
  }
}
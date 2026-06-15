import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final nameController = TextEditingController();
  final mobileController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final heightController = TextEditingController();
  final weightController = TextEditingController();

  String gender = "Male";
  String goal = "Maintain Same Body";

  bool loading = false;

  Future<void> signup() async {
    if (emailController.text.isEmpty ||
        passwordController.text.isEmpty ||
        nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill required fields")),
      );
      return;
    }

    try {
      setState(() => loading = true);

      // 1. Create Auth user
      UserCredential userCredential =
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      final uid = userCredential.user!.uid;

      // 2. Store user profile in Firestore
      await FirebaseFirestore.instance.collection("users").doc(uid).set({
        "uid": uid,
        "name": nameController.text.trim(),
        "mobile": mobileController.text.trim(),
        "email": emailController.text.trim(),
        "gender": gender,
        "height_cm": double.tryParse(heightController.text) ?? 0,
        "weight_kg": double.tryParse(weightController.text) ?? 0,
        "goal": goal,
        "createdAt": FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message ?? "Signup failed")),
      );
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Widget buildField(TextEditingController controller, String hint,
      {bool obscure = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.white54),
          enabledBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.white24),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 60),

            const Text(
              "SIGN UP",
              style: TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 30),

            buildField(nameController, "Name"),
            buildField(mobileController, "Mobile Number"),
            buildField(emailController, "Email"),
            buildField(passwordController, "Password", obscure: true),
            buildField(heightController, "Height (cm)"),
            buildField(weightController, "Weight (kg)"),

            const SizedBox(height: 20),

            /// GENDER
            DropdownButtonFormField<String>(
              value: gender,
              dropdownColor: Colors.black,
              style: const TextStyle(color: Colors.white),
              items: const [
                DropdownMenuItem(value: "Male", child: Text("Male")),
                DropdownMenuItem(value: "Female", child: Text("Female")),
                DropdownMenuItem(value: "Other", child: Text("Other")),
              ],
              onChanged: (value) {
                setState(() {
                  gender = value!;
                });
              },
              decoration: const InputDecoration(
                labelText: "Gender",
                labelStyle: TextStyle(color: Colors.white),
              ),
            ),

            const SizedBox(height: 15),

            /// GOAL
            DropdownButtonFormField<String>(
              value: goal,
              dropdownColor: Colors.black,
              style: const TextStyle(color: Colors.white),
              items: const [
                DropdownMenuItem(
                    value: "Maintain Same Body",
                    child: Text("Maintain Same Body")),
                DropdownMenuItem(
                    value: "Gain Weight", child: Text("Gain Weight")),
                DropdownMenuItem(
                    value: "Lose Weight", child: Text("Lose Weight")),
              ],
              onChanged: (value) {
                setState(() {
                  goal = value!;
                });
              },
              decoration: const InputDecoration(
                labelText: "Goal",
                labelStyle: TextStyle(color: Colors.white),
              ),
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: loading ? null : signup,
                child: loading
                    ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : const Text("Create Account"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
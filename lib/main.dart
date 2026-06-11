import 'package:flutter/material.dart';
import 'dart:io';
import 'dart:convert';
import 'package:path_provider/path_provider.dart';

void main() {
  runApp(const MyApp());
}


class User {
  String name;
  int age;

  User({required this.name, required this.age});

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'age': age,
    };
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      name: json['name'],
      age: json['age'],
    );
  }
}


class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'JSON Profile',
      theme: ThemeData(
        primaryColor: Colors.blueGrey,
      ),
      home: const MyHomePage(),
    );
  }
}


class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController ageController = TextEditingController();

  User? savedUser;

  @override
  void initState() {
    super.initState();
    loadUser();
  }
  @override
  void dispose() {
    nameController.dispose();
    ageController.dispose();
    super.dispose();
  }



  


  Future<File> getFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/user.json');
  }


  Future<void> saveUser(User user) async {
    final file = await getFile();
    String data = jsonEncode(user.toJson());
    await file.writeAsString(data);

    setState(() {
      savedUser = user;
    });
 
 
  }

  Future<void> loadUser() async {
    try {
      final file = await getFile();

      if (await file.exists()) {
        String data = await file.readAsString();
        Map<String, dynamic> jsonData = jsonDecode(data);

        setState(() {
          savedUser = User.fromJson(jsonData);
          nameController.text = savedUser!.name;
          ageController.text = savedUser!.age.toString();
        });
      }
    } catch (e) {
      
      debugPrint("Error loading user: $e");
    }
  }


  @override

  
//input section
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Save user profile to JSON"),
        backgroundColor: Colors.deepPurple,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: "Name",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: ageController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Age",
                border: OutlineInputBorder(),
              ),
            ),



            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () {
                final user = User(
                  name: nameController.text,
                  age: int.tryParse(ageController.text) ?? 0,
                );

                saveUser(user);
              },
              child: const Text("Save"),
            ),

            const SizedBox(height: 20),

            if (savedUser != null)
              Text(
                "Saved: ${savedUser!.name}, Age: ${savedUser!.age}",
                style: const TextStyle(fontSize: 18),
              ),
          ],
        ),
      ),
    );
  }
}
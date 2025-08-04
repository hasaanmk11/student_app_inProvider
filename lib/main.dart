import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'model/student_model.dart';
import 'functions/db_functions.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final studentProvider = StudentProvider();
  await studentProvider.initializeDB();
  runApp(
    ChangeNotifierProvider(
      create: (context) => studentProvider,
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Student List',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});
  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Provider.of<StudentProvider>(context, listen: false).fetchStudents();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<StudentProvider>(context);
    final students = provider.filtered;

    return Scaffold(
      backgroundColor: Colors.deepPurple.shade50,
      
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
            
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 8,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: TextFormField(
                  controller: searchController,
                  onChanged: (query) {
                    provider.searchStudent(query);
                  },
                  decoration: InputDecoration(
                    prefixIcon: Icon(Icons.search, color: Colors.deepPurple),
                    labelText: 'Search here...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide.none,
                    ),
                    fillColor: Colors.white,
                  ),
                ),
              ),

              const SizedBox(height: 16),

         
              Expanded(
                child:
                    students.isEmpty
                        ? Center(child: Text("No students found!"))
                        : ListView.builder(
                          itemCount: students.length,
                          itemBuilder: (context, index) {
                            final student = students[index];
                            return Card(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: ListTile(
                                subtitle: Text(student.age),
                                leading:
                                    student.images.isNotEmpty
                                        ? Container(
                                          width: 50,
                                          height: 50,
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                            color: Colors.grey[300],
                                          ),
                                          child: ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                            child: Image.file(
                                              File(student.images),
                                              fit: BoxFit.cover,
                                            ),
                                          ),
                                        )
                                        : Icon(
                                          Icons.image_not_supported,
                                          size: 50,
                                        ),
                                title: Text(
                                  student.name,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: Icon(
                                        Icons.edit,
                                        color: Colors.blue,
                                      ),
                                      onPressed: () {
                                        _showEditDialog(context, student);
                                      },
                                    ),
                                    IconButton(
                                      icon: Icon(
                                        Icons.delete,
                                        color: Colors.red,
                                      ),
                                      onPressed: () {
                                        showDialog(
                                          context: context,
                                          builder: (context) {
                                            return AlertDialog(
                                              title: Text("Are you sure?"),
                                              actions: [
                                                TextButton(
                                                  onPressed:
                                                      () => Navigator.pop(
                                                        context,
                                                      ),
                                                  child: Text("Cancel"),
                                                ),
                                                ElevatedButton(
                                                  onPressed: () {
                                                    provider.deleteStudent(
                                                      student.key!,
                                                    );
                                                    Navigator.pop(context);
                                                  },
                                                  child: Text("Yes"),
                                                ),
                                              ],
                                            );
                                          },
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
              ),

              // Add Student button
              Container(
                decoration: BoxDecoration(
                  color: Colors.blue,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: IconButton(
                  onPressed: () {
                    _showAddDialog(context);
                  },
                  icon: Icon(Icons.add, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void _showEditDialog(BuildContext context, StudentModel student) {
  final provider = Provider.of<StudentProvider>(context, listen: false);
  final nameController = TextEditingController(text: student.name);
  final ageController = TextEditingController(text: student.age);
  String imagePath = student.images;

  showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text("Edit Student"),  
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: nameController,
                decoration: InputDecoration(labelText: "Name"),
              ),
              TextField(
                controller: ageController,
                decoration: InputDecoration(labelText: "Age"),
              ),
              SizedBox(height: 10),
              imagePath.isEmpty
                  ? Icon(Icons.person, size: 50)
                  : Image.file(File(imagePath), height: 50),
              TextButton(
                onPressed: () async {
                  FilePickerResult? result = await FilePicker.platform
                      .pickFiles(type: FileType.image);
                  if (result != null) {
                    imagePath = result.files.single.path!;
                  }
                },
                child: Text("Pick Image"),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              provider.editStudent(
                student.key!,
                nameController.text,
                ageController.text,
                imagePath,
              );
              Navigator.pop(context);
            },
            child: Text("Save", style: TextStyle(color: Colors.blue)),
          ),
        ],
      );
    },
  );
}

void _showAddDialog(BuildContext context) {
  final provider = Provider.of<StudentProvider>(context, listen: false);
  final nameController = TextEditingController();
  final ageController = TextEditingController();
  String imagePath = "";

  showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text("Add Student"),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: nameController,
                decoration: InputDecoration(labelText: "Name"),
              ),
              TextField(
                controller: ageController,
                decoration: InputDecoration(labelText: "Age"),
              ),
              TextButton(
                onPressed: () async {
                  FilePickerResult? result = await FilePicker.platform
                      .pickFiles(type: FileType.image);
                  if (result != null) {
                    imagePath = result.files.single.path!;
                  }
                },
                child: Text("Pick Image"),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              provider.addStudent(
                nameController.text,
                ageController.text,
                imagePath,
              );
              Navigator.pop(context);
            },
            child: Text("Add", style: TextStyle(color: Colors.green)),
          ),
        ],
      );
    },
  );
}

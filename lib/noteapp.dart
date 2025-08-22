import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

class NoteScreen extends StatefulWidget {
  const NoteScreen({super.key});

  @override
  State<NoteScreen> createState() => _NoteScreenState();
}

class _NoteScreenState extends State<NoteScreen> {
  TextEditingController titleController = TextEditingController();
  TextEditingController categoryController = TextEditingController();
  TextEditingController descriptionController = TextEditingController();
  TextEditingController dateController = TextEditingController();

  List<Map<String, String>> notes = [];

  late Box box;

  int? editingIndex;

  void addNotes() {
    setState(() {
      notes.add({
        'title': titleController.text,
        'category': categoryController.text,
        'description': descriptionController.text,
        'date': dateController.text
      });
    });

    saveNotes();
    print(notes);

    clearControllers();
    Navigator.pop(context);
  }

  void deleteNotes(int index) {
    setState(() {
      notes.removeAt(index);
    });
    saveNotes();
  }

  void editnotes(int index) {
    editingIndex = index;

    titleController.text = notes[index]['title'] ?? "";
    categoryController.text = notes[index]["category"] ?? "";
    descriptionController.text = notes[index]["description"] ?? "";
    dateController.text = notes[index]["date"] ?? "";

    showBottomSheetNote();
  }

  void initState() {
    super.initState();
    openBox();
  }

  openBox() async {
    box = await Hive.box('mybox');
    loadNotes();
  }

  void loadNotes() {
    final storedNotes = box.get('notes');
    if (storedNotes is List) {
      setState(() {
        notes = List<Map<String, String>>.from(
            storedNotes.map((e) => Map<String, String>.from(e)));
      });
    }
  }

  void saveNotes() {
    setState(() {
      box.put('notes', notes.map((e) => Map<String, String>.from(e)).toList());
    });
  }

  void clearControllers() {
    titleController.clear();
    categoryController.clear();
    descriptionController.clear();
    dateController.clear();
  }

  void updateNotes() {
    setState(() {
      notes[editingIndex!] = ({
        'title': titleController.text,
        'category': categoryController.text,
        'description': descriptionController.text,
        'date': dateController.text,
      });
    });
    saveNotes();
    editingIndex = null;
    clearControllers();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("NoteApp"),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: const EdgeInsets.all(15.0),
        child: GridView.builder(
            itemCount: notes.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, crossAxisSpacing: 10, mainAxisSpacing: 10),
            itemBuilder: (context, index) {
              return Container(
                decoration: BoxDecoration(
                  color: Colors.blue,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(15.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            notes[index]['title']!,
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 18),
                          ),
                          Spacer(),
                          IconButton(
                              onPressed: () {
                                editnotes(index);
                              },
                              icon: Icon(Icons.edit, color: Colors.white)),
                          IconButton(
                              onPressed: () {
                                deleteNotes(index);
                              },
                              icon: Icon(
                                Icons.delete,
                                color: Colors.red,
                              )),
                        ],
                      ),
                      SizedBox(height: 15),
                      Text(
                        notes[index]['category']!,
                        style: TextStyle(fontSize: 16),
                      ),
                      SizedBox(height: 15),
                      Text(
                        notes[index]['description']!,
                        style: TextStyle(fontSize: 15),
                      ),
                      SizedBox(height: 15),
                      Text(
                        notes[index]['date']!,
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 20),
                      ),
                    ],
                  ),
                ),
              );
            }),
      ),
      floatingActionButton: FloatingActionButton(
          onPressed: () {
            editingIndex = null;
            clearControllers();
            showBottomSheetNote();
          },
          child: Text("+")),
    );
  }

  showBottomSheetNote() {
    showModalBottomSheet(
        context: context,
        builder: (BuildContext context) {
          return Container(
            child: Padding(
              padding: const EdgeInsets.all(10.0),
              child: Column(
                children: [
                  TextField(
                    controller: titleController,
                    decoration: InputDecoration(
                        labelText: "Title",
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15))),
                  ),
                  SizedBox(height: 10),
                  TextField(
                    controller: categoryController,
                    decoration: InputDecoration(
                        labelText: "Category",
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15))),
                  ),
                  SizedBox(height: 10),
                  TextField(
                    controller: descriptionController,
                    decoration: InputDecoration(
                        labelText: "Description",
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15))),
                  ),
                  SizedBox(height: 10),
                  TextField(
                    controller: dateController,
                    decoration: InputDecoration(
                        labelText: "Date",
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15))),
                  ),
                  SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton(
                        onPressed: () {
                          if (editingIndex == null) {
                            addNotes();
                          } else {
                            updateNotes();
                          }
                        },
                        child: Text(editingIndex == null ? "Add" : "Update"),
                      ),
                      SizedBox(width: 10),
                      ElevatedButton(
                        onPressed: () {
                          editingIndex = null;
                          clearControllers();
                          Navigator.pop(context);
                        },
                        child: Text("Cancel"),
                      ),
                    ],
                  )
                ],
              ),
            ),
          );
        });
  }
}
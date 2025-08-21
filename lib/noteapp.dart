import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

class Noteapp extends StatefulWidget {
  const Noteapp({super.key});

  @override
  State<Noteapp> createState() => _NoteappState();
}

class _NoteappState extends State<Noteapp> {

TextEditingController titlecontroller=TextEditingController();
TextEditingController categorycontroller=TextEditingController();
TextEditingController descriptioncontroller=TextEditingController();
TextEditingController datecontroller=TextEditingController();


List<Map<String,String>> notes=[];

late Box box;

void addNotes(){
  setState(() {
    notes.add({
      'title':titlecontroller.text,
      'category':categorycontroller.text,
      'description':descriptioncontroller.text,
      'date':datecontroller.text
    });
  });

  print(notes);

  titlecontroller.clear();
  categorycontroller.clear();
  descriptioncontroller.clear();
  datecontroller.clear();
  Navigator.pop(context);

  saveNotes();
}

void initState(){
  super.initState();
  openBox();
}

openBox()async{
box=await Hive.box('mybox');
loadNotes();
}


void loadNotes(){
  List<Map<String,String>>? notesItems=box.get("notes")?.cast<String>();
  if(notesItems !=null){
    setState(() {
      notes=List<Map<String,String>>.from(notesItems);
    });
  }
}

void saveNotes(){
  setState(() {
    box.put('notes', notes.map((e)=> Map<String, String>.from(e)).toList());
  });
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Note App"),backgroundColor: Colors.blue,centerTitle: true),

      body: Expanded(child: GridView.builder(
        itemCount: notes.length,
        gridDelegate: 
      SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2,crossAxisSpacing: 10,mainAxisSpacing: 10), 
      itemBuilder: (context,index){
        return Container(
          decoration: BoxDecoration(
            color: Colors.cyanAccent,
            borderRadius: BorderRadius.circular(15),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Text(notes[index]['title']!,style: TextStyle(fontWeight: FontWeight.bold,fontSize: 20),
                  ),
                
              
              Spacer(),
              IconButton(onPressed: (){}, icon: Icon(Icons.edit),),
              IconButton(onPressed: (){}, icon: Icon(Icons.delete,color: Colors.red,)),
                ],
              ),
              SizedBox(height: 15),
              Text(notes[index]['category']!,style: TextStyle(fontSize: 18)),
              SizedBox(height: 15),
              Text(notes[index]['description']!,style: TextStyle(fontSize: 18)),
              SizedBox(height: 15),
              Text(notes[index]['date']!,style: TextStyle(fontSize: 20,fontWeight: FontWeight.bold)),
            ],
            
          ),
        );
      })),

      floatingActionButton: FloatingActionButton(onPressed: (){
        showBottomSheetNote();
      },child: Text("+")),


    );
  }

  showBottomSheetNote(){
    showModalBottomSheet(context: context, builder: (BuildContext context){
      return Container(
        child: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Column(
            children: [
              
              SizedBox(height: 10),
              TextField(
                controller: titlecontroller,
                decoration: InputDecoration(labelText: "Title",
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)))),
               
               SizedBox(height: 10),
              TextField(
                controller: categorycontroller,
                decoration: InputDecoration(labelText: "Category",
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)))),
               
               SizedBox(height: 10),
              TextField(
                controller: descriptioncontroller,
                decoration: InputDecoration(labelText: "Description",
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)))),
               
               SizedBox(height: 10),
              TextField(
                controller: datecontroller,
                decoration: InputDecoration(labelText: "Date",
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)))),
              
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(onPressed: (){
                    addNotes();
                  }, child: Text("Add")),
                  ElevatedButton(onPressed: (){
                    Navigator.pop(context);
                  }, 
                  child: Text("cancel")),
                ],
              ),
              
            ],
          ),
        ),
      );
    });
  }
}
import 'package:flutter/material.dart';

import 'DB_helper.dart';

class Homescreen extends StatefulWidget {
  const Homescreen({super.key});

  @override
  State<Homescreen> createState() => _HomescreenState();
}

class _HomescreenState extends State<Homescreen> {
  int count = 0;
  bool isShow = false;

  final db = DbHelper.getInstance;
  List<Map<String, dynamic>> flashcards = [];

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    loadData();
  }

  void loadData() async {
    var data = await db.getAllRecords();
    setState(() {
      flashcards = data;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade300,
      appBar: AppBar(
        title: Text(
          'Flash Card',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        backgroundColor: Colors.lightBlueAccent.shade700,
        elevation: 4,
        shadowColor: Colors.blueGrey,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.vertical(
            bottom: Radius.circular(40),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: IconButton(
              onPressed: () {
                dialogBox();
              },
              icon: Icon(Icons.add, color: Colors.blueGrey),
              style: IconButton.styleFrom(backgroundColor: Colors.white),
            ),
          ),
        ],
      ),
      body: Container(
        child: Center(
          child: flashcards.isEmpty
              ? const Text(
                  'No flashcards yet.\nTap + to add one!',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18, color: Colors.black54),
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    InkWell(
                      onLongPress: () {
                        DeletedialogBox(flashcards[count]['S_NO']);
                        if (count > 0) count--;
                        setState(() {});
                      },
                      child: Container(
                        width: MediaQuery.of(context).size.width * .75,
                        height: MediaQuery.of(context).size.height * .4,
                        constraints: BoxConstraints(
                          maxHeight: MediaQuery.of(context).size.height * 0.6,
                        ),
                        child: Card(
                          elevation: 5,
                          color: Colors.cyanAccent,
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: SingleChildScrollView(
                              child: isShow
                                  ? Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    flashcards[count][DbHelper.Column_Question],
                                    style: const TextStyle(fontSize: 18, color: Colors.black),
                                  ),
                                  const Divider(),
                                  Text(
                                    flashcards[count][DbHelper.Column_Answer],
                                    style: const TextStyle(fontSize: 16),
                                  ),
                                ],
                              )
                                  : Text(
                                flashcards[count][DbHelper.Column_Question],
                                style: const TextStyle(fontSize: 18, color: Colors.black),
                              ),
                            ),
                          ),
                        ),
                      ),

                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        IconButton(
                          onPressed: () {
                            setState(() {
                              if (count > 0) count--;
                            });
                          },
                          icon: const Icon(Icons.arrow_back_ios_new, size: 30),
                        ),
                        Column(
                          spacing: 10,
                          children: [
                            ElevatedButton(
                              onPressed: () {
                                setState(() {
                                  isShow = !isShow;
                                });
                              },
                              child: Text(
                                'Show Answer',
                                style: TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            Text(
                              '${count + 1}/${flashcards.length}',
                              style: TextStyle(
                                color: Colors.black,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                        IconButton(
                          onPressed: () {
                            setState(() {
                              if (count < flashcards.length - 1) count++;
                            });
                          },
                          icon: const Icon(Icons.arrow_forward_ios, size: 30),
                        ),
                      ],
                    ),
                  ],
                ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          updateDialogBox(
            flashcards[count]['S_NO'],
            flashcards[count]['Question'],
            flashcards[count]['Answer'],
          );
        },
        child: Icon(Icons.edit_outlined),
      ),
    );
  }

  void dialogBox() {
    final questionController = TextEditingController();
    final answerController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Question & Answer'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: questionController,
                maxLines: 2,
                minLines: 1,
                textInputAction: TextInputAction.newline,
                decoration: const InputDecoration(
                  labelText: "Question",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: answerController,
                maxLines: 4,
                minLines: 2,
                textInputAction: TextInputAction.newline,
                decoration: const InputDecoration(
                  labelText: "Answer",
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                if (questionController.text.isNotEmpty &&
                    answerController.text.isNotEmpty) {
                  await db.insertDB(
                    ques: questionController.text,
                    ans: answerController.text,
                  );
                  loadData();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Flashcard Added'),
                      backgroundColor: Colors.blue,
                    ),
                  );
                }
                  Navigator.pop(context);
              },
              child: const Text(
                'Add',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: TextButton.styleFrom(
                backgroundColor: Colors.blue,
                minimumSize: Size(100, 40),
              ),
            ),
          ],
        );
      },
    );
  }

  void DeletedialogBox(int index) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete'),
          content: Text('Are you want to delete?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                db.deleteRecord(index);
                loadData();
                if (count > 0) count--;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Flashcard Deleted'),
                    backgroundColor: Colors.red,
                  ),
                );
                Navigator.pop(context);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  void updateDialogBox(int id, String oldQ, String oldA) {
    final questionController = TextEditingController(text: oldQ);
    final answerController = TextEditingController(text: oldA);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Update Flashcard'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: questionController,
                maxLines: 2,
                minLines: 1,
                textInputAction: TextInputAction.newline,
                decoration: const InputDecoration(
                  labelText: "Question",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: answerController,
                maxLines: 4,
                minLines: 2,
                textInputAction: TextInputAction.newline,
                decoration: const InputDecoration(
                  labelText: "Answer",
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                await db.updateRecord(
                  sNo: id,
                  newQuestion: questionController.text,
                  newAnswer: answerController.text,
                );
                loadData();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Flashcard Updated'),
                    backgroundColor: Colors.green,
                  ),
                );
                Navigator.pop(context);
              },
              child: const Text('Update'),
            ),
          ],
        );
      },
    );
  }
}

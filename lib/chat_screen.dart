import 'package:flutter/material.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';

class ChatScreen extends StatefulWidget {
  final String userName;

  const ChatScreen({
    super.key,
    required this.userName,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class Message {
  String text;
  bool isMe;
  bool deletedForEveryone;
  bool edited;

  Message({
    required this.text,
    required this.isMe,
    this.deletedForEveryone = false,
    this.edited = false,
  });
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController controller = TextEditingController();

  List<Message> messages = [
    Message(text: "السلام عليكم", isMe: false),
    Message(text: "وعليكم السلام", isMe: true),
  ];

bool isRecording = false;

final AudioRecorder recorder = AudioRecorder();

String? audioPath;
Future<void> startRecording() async {
  if (await recorder.hasPermission()) {

    final dir = await getTemporaryDirectory();

    audioPath =
        "${dir.path}/${DateTime.now().millisecondsSinceEpoch}.m4a";

    await recorder.start(
      const RecordConfig(),
      path: audioPath!,
    );

    setState(() {
      isRecording = true;
    });
  }
}
Future<void> stopRecording() async {

  await recorder.stop();

  setState(() {
    isRecording = false;
  });

  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text("تم حفظ التسجيل"),
    ),
  );
}
  void sendMessage() {
    if (controller.text.trim().isEmpty) return;

    setState(() {
      messages.add(
        Message(
          text: controller.text,
          isMe: true,
        ),
      );
    });

    controller.clear();
  }

  void editMessage(int index) {
    TextEditingController editController =
        TextEditingController(text: messages[index].text);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("تعديل الرسالة"),
        content: TextField(controller: editController),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                messages[index].text = editController.text;
                messages[index].edited = true;
              });

              Navigator.pop(context);
            },
            child: const Text("حفظ"),
          )
        ],
      ),
    );
  }

  void showMessageOptions(int index) {
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text("تعديل"),
              onTap: () {
                Navigator.pop(context);
                editMessage(index);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete),
              title: const Text("حذف عندي"),
              onTap: () {
                setState(() {
                  messages.removeAt(index);
                });

                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_forever),
              title: const Text("حذف للجميع"),
              onTap: () {
                setState(() {
                  messages[index].deletedForEveryone = true;
                });

                Navigator.pop(context);
              },
            ),
          ],
        );
      },
    );
  }

  Widget buildMessage(Message msg, int index) {
    return GestureDetector(
      onLongPress: () {
        if (msg.isMe) {
          showMessageOptions(index);
        }
      },
      child: Align(
        alignment:
            msg.isMe ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          margin: const EdgeInsets.all(8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color:
                msg.isMe ? Colors.green : Colors.grey.shade800,
            borderRadius: BorderRadius.circular(15),
          ),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.end,
            children: [
              Text(
                msg.deletedForEveryone
                    ? "تم حذف هذه الرسالة"
                    : msg.text,
                style: const TextStyle(color: Colors.white),
              ),
              if (msg.edited)
                const Text(
                  "تم التعديل",
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 10,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,

      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text(widget.userName),
      ),

      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: messages.length,
              itemBuilder: (context, index) {
                return buildMessage(
                  messages[index],
                  index,
                );
              },
            ),
          ),

          Container(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
              IconButton(
  icon: Icon(
    isRecording ? Icons.stop : Icons.mic,
    color: Colors.green,
  ),
  onPressed: () {
    print("تم الضغط على الميكروفون");

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("تم الضغط"),
      ),
    );
  },
),

                Expanded(
                  child: TextField(
                    controller: controller,
                    style: const TextStyle(
                      color: Colors.white,
                    ),
                    decoration: const InputDecoration(
                      hintText: "اكتب رسالة...",
                      hintStyle:
                          TextStyle(color: Colors.white54),
                    ),
                  ),
                ),

                IconButton(
                  icon: const Icon(
                    Icons.send,
                    color: Colors.green,
                  ),
                  onPressed: sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
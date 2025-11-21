import 'package:chat_buddy/apptheme/appcolors.dart';
import 'package:chat_buddy/message.dart';
import 'package:chat_buddy/themenotifier.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

class Homepage extends ConsumerStatefulWidget {
  const Homepage({super.key});

  @override
  ConsumerState<Homepage> createState() => _HomepageState();
}

class _HomepageState extends ConsumerState<Homepage> {
  final TextEditingController controller = TextEditingController();
  final List<Message> messages = [
    Message(isUser: true, text: 'Hi'),
    Message(isUser: false, text: 'hey'),
    Message(isUser: true, text: 'How are you'),
    Message(isUser: false, text: 'Fine'),
  ];

  void callgemini() async {
    try {
      if (controller.text.isNotEmpty) {
        messages.add(Message(isUser: true, text: controller.text));
      }
      final model = GenerativeModel(
        model: "gemini-3-pro-preview",
        apiKey: dotenv.env["GOOGLE_API_KEY"]!,
      );
      final prompt = controller.text.trim();
      final content = [Content.text(prompt)];
      final response = await model.generateContent(content);

      setState(() {
        messages.add(Message(isUser: false, text: response.text!));
      });
      controller.clear();
    } catch (error) {
      print(error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentTheme = ref.read(themeprovider);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.background,
        elevation: 1,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Image.asset('assets/gpt-robot.png'),
                SizedBox(width: 10),
                Text('Chat Buddy'),
              ],
            ),
            GestureDetector(
              onTap: () {
                print('tapped');
                ref.read(themeprovider.notifier).toogleTheme();
              },
              child: (currentTheme == ThemeMode.dark)
                  ? Icon(Icons.sunny)
                  : Icon(Icons.dark_mode),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final message = messages[index];
                return ListTile(
                  title: Align(
                    alignment: message.isUser
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Container(
                      padding: EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: message.isUser
                            ? Appcolors.primary
                            : Colors.grey[300],
                        borderRadius: message.isUser
                            ? BorderRadius.only(
                                topLeft: Radius.circular(20),
                                bottomRight: Radius.circular(20),
                                bottomLeft: Radius.circular(20),
                              )
                            : BorderRadius.only(
                                topRight: Radius.circular(20),
                                bottomRight: Radius.circular(20),
                                bottomLeft: Radius.circular(20),
                              ),
                      ),
                      child: Text(
                        message.text,
                        style: TextStyle(
                          color: message.isUser ? Colors.white : Colors.black,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(
              bottom: 32,
              top: 16.0,
              left: 16,
              right: 16,
            ),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(32),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.5),
                    spreadRadius: 5,
                    blurRadius: 7,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller,
                      style: Theme.of(context).textTheme.titleSmall,
                      decoration: InputDecoration(
                        labelStyle: TextStyle(color: Colors.black),
                        hintText: 'Write your message',
                        hintStyle: Theme.of(
                          context,
                        ).textTheme.titleSmall!.copyWith(color: Colors.grey),
                        contentPadding: EdgeInsets.symmetric(horizontal: 20),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  SizedBox(width: 8),
                  Padding(
                    padding: EdgeInsets.all(16),
                    child: InkWell(
                      onTap: callgemini,
                      child: Image.asset('assets/send.png'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

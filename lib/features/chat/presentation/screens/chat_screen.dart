import 'dart:io';
import 'package:ai_chatbot/features/chat/model/chat_message.dart';
import 'package:ai_chatbot/features/chat/presentation/screens/chat_history_screen.dart';
import 'package:ai_chatbot/features/chat/presentation/screens/contact_lawyer_screen.dart';
import 'package:ai_chatbot/features/profile/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:ai_chatbot/features/auth/cubit/auth_cubit.dart';
import 'package:ai_chatbot/features/chat/cubit/chat_cubit.dart';


class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<File> _selectedFiles = [];
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source);
    if (pickedFile != null) {
      setState(() {
        _selectedFiles.add(File(pickedFile.path));
      });
    }
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(allowMultiple: true);
    if (result != null) {
      setState(() {
        _selectedFiles.addAll(result.paths.map((p) => File(p!)));
      });
    }
  }

  void _showAttachmentOptions() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Gallery'),
              onTap: () {
                Navigator.pop(ctx);
                _pickImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Camera'),
              onTap: () {
                Navigator.pop(ctx);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.attach_file),
              title: const Text('File'),
              onTap: () {
                Navigator.pop(ctx);
                _pickFile();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _sendMessage() {
    if (_controller.text.trim().isEmpty && _selectedFiles.isEmpty) return;
    final text = _controller.text;
    _controller.clear();
    final files = List<File>.from(_selectedFiles);
    _selectedFiles.clear();
    setState(() {}); // rebuild to clear file preview
    context.read<ChatCubit>().sendMessage(text, attachments: files);
  }

void _startNewChat() {
  context.read<ChatCubit>().clearMessages();
  setState(() {
    _selectedFiles.clear();
    _controller.clear();
  });
}

@override
Widget build(BuildContext context) {
  return BlocConsumer<ChatCubit, ChatState>(
    listener: (context, state) {
      if (state is ChatLoaded) {
        _scrollToBottom();
      } else if (state is ChatError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(state.message)),
        );
        context.read<ChatCubit>().clearError();
      }
    },
    builder: (context, chatState) {
      return BlocBuilder<AuthCubit, AuthState>(
        builder: (context, authState) {
          final isAuthenticated = authState is AuthSuccess && !authState.isGuest;

          return Scaffold(
            appBar: isAuthenticated
                ? AppBar(
                    title: const Text('AI Legal Assistant'),
                    leading: Builder(
                      builder: (context) => IconButton(
                        icon: const Icon(Icons.menu),
                        onPressed: () => Scaffold.of(context).openDrawer(),
                      ),
                    ),
                    actions: [
                      IconButton(
                        icon: const Icon(Icons.person),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (ctx) => const SettingsScreen()),
                          );
                        },
                      ),
                    ],
                  )
                : AppBar(
                    title: const Text('AI Legal Assistant'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
                        child: const Text('Login'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pushReplacementNamed(context, '/signup'),
                        child: const Text('Sign Up'),
                      ),
                    ],
                  ),
            drawer: isAuthenticated
                ? Drawer(
                    child: ListView(
                      padding: EdgeInsets.zero,
                      children: [
                        const DrawerHeader(
                          decoration: BoxDecoration(color: Colors.blue),
                          child: Text(
                            'AI Legal Assistant',
                            style: TextStyle(color: Colors.white, fontSize: 24),
                          ),
                        ),
                        ListTile(
                          leading: const Icon(Icons.chat),
                          title: const Text('New Chat'),
                          onTap: () {
                            Navigator.pop(context);
                            _startNewChat();
                          },
                        ),
                        ListTile(
                          leading: const Icon(Icons.history),
                          title: const Text('View Chat History'),
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (ctx) => const ChatHistoryScreen()),
                            );
                          },
                        ),
                        ListTile(
                          leading: const Icon(Icons.gavel),
                          title: const Text('Contact a Lawyer'),
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (ctx) => const ContactLawyerScreen()),
                            );
                          },
                        ),
                        ListTile(
                          leading: const Icon(Icons.settings),
                          title: const Text('App Settings'),
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (ctx) => const SettingsScreen()),
                            );
                          },
                        ),
                        const Divider(),
                        ListTile(
                          leading: const Icon(Icons.logout),
                          title: const Text('Logout'),
                          onTap: () {
                            Navigator.pop(context);
                            context.read<AuthCubit>().logOut();
                          },
                        ),
                      ],
                    ),
                  )
                : null, // No drawer for guest
            body: Column(
              children: [
                Expanded(
                  child: chatState is ChatLoading && context.read<ChatCubit>().messages.isEmpty
                      ? const Center(child: CircularProgressIndicator())
                      : ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.all(8),
                          itemCount: context.read<ChatCubit>().messages.length,
                          itemBuilder: (ctx, index) {
                            final msg = context.read<ChatCubit>().messages[index];
                            return _buildMessageBubble(msg);
                          },
                        ),
                ),
                if (_selectedFiles.isNotEmpty)
                  Container(
                    height: 80,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _selectedFiles.length,
                      itemBuilder: (ctx, index) {
                        final file = _selectedFiles[index];
                        return Stack(
                          children: [
                            Container(
                              width: 70,
                              height: 70,
                              margin: const EdgeInsets.only(right: 8),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: file.path.toLowerCase().endsWith('.jpg') ||
                                      file.path.toLowerCase().endsWith('.png')
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: Image.file(file, fit: BoxFit.cover),
                                    )
                                  : const Icon(Icons.insert_drive_file, size: 40),
                            ),
                            Positioned(
                              top: 0,
                              right: 8,
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _selectedFiles.removeAt(index);
                                  });
                                },
                                child: Container(
                                  decoration: const BoxDecoration(
                                    color: Colors.red,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.close, size: 16, color: Colors.white),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        offset: const Offset(0, -2),
                        blurRadius: 4,
                        color: Colors.grey.withOpacity(0.2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.attach_file),
                        onPressed: _showAttachmentOptions,
                      ),
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          decoration: const InputDecoration(
                            hintText: 'Type your message...',
                            border: OutlineInputBorder(),
                          ),
                          onSubmitted: (_) => _sendMessage(),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.send),
                        onPressed: _sendMessage,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      );
    },
  );
}

  Widget _buildMessageBubble(ChatMessage message) {
    final isUser = message.sender == Sender.user;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!isUser) const CircleAvatar(radius: 12, child: Icon(Icons.smart_toy, size: 14)),
          const SizedBox(width: 8),
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isUser ? Colors.blue[100] : Colors.grey[200],
                borderRadius: BorderRadius.circular(12).copyWith(
                  bottomLeft: isUser ? null : const Radius.circular(0),
                  bottomRight: isUser ? const Radius.circular(0) : null,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(message.text),
                  if (message.localAttachmentPaths != null && message.localAttachmentPaths!.isNotEmpty)
                    const SizedBox(height: 8),
                  if (message.localAttachmentPaths != null && message.localAttachmentPaths!.isNotEmpty)
                    Wrap(
                      children: message.localAttachmentPaths!.map((path) {
                        return Container(
                          width: 50,
                          height: 50,
                          margin: const EdgeInsets.only(right: 4, top: 4),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: path.toLowerCase().endsWith('.jpg') ||
                                  path.toLowerCase().endsWith('.png')
                              ? Image.file(File(path), fit: BoxFit.cover)
                              : const Icon(Icons.insert_drive_file),
                        );
                      }).toList(),
                    ),
                ],
              ),
            ),
          ),
          if (isUser) const SizedBox(width: 8),
          if (isUser) const CircleAvatar(radius: 12, child: Icon(Icons.person, size: 14)),
        ],
      ),
    );
  }
}
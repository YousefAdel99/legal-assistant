import 'dart:io';
import 'package:dio/dio.dart';
import 'dart:developer';
import 'package:ai_chatbot/features/chat/model/chat_message.dart';
import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:ai_chatbot/core/services/dio_helper.dart';
part 'chat_state.dart';

class ChatCubit extends Cubit<ChatState> {
  ChatCubit() : super(ChatInitial());

  List<ChatMessage> _messages = [];

  List<ChatMessage> get messages => List.unmodifiable(_messages);

  Future<void> sendMessage(String text, {List<File>? attachments}) async {
    // Add user message immediately
    final userMessage = ChatMessage.user(
      text,
      localPaths: attachments?.map((f) => f.path).toList(),
    );
    _messages = [..._messages, userMessage];
    emit(ChatLoaded(messages: _messages));

    // Prepare request
    emit(ChatLoading());
    try {
      // If there are attachments, send as multipart
      if (attachments != null && attachments.isNotEmpty) {
        final formData = FormData();
        formData.fields.add(MapEntry('text', text));
        for (int i = 0; i < attachments.length; i++) {
          final file = attachments[i];
          final fileName = file.path.split('/').last;
          formData.files.add(
            MapEntry(
              'attachments[$i]',
              await MultipartFile.fromFile(file.path, filename: fileName),
            ),
          );
        }

        final response = await DioHelper.postData(
          url: '/chat', // replace with your endpoint
          data: formData,
        );

        if (response.statusCode == 200) {
          final botReply = response.data['reply']; // adjust according to API
          final botMessage = ChatMessage.bot(botReply);
          _messages = [..._messages, botMessage];
          emit(ChatLoaded(messages: _messages));
        } else {
          emit(
            ChatError(
              message: 'Failed to send message: ${response.statusCode}',
            ),
          );
        }
      } else {
        // Simple text message
        final response = await DioHelper.postData(
          url: '/chat',
          data: {'text': text},
        );

        if (response.statusCode == 200) {
          final botReply = response.data['reply'];
          final botMessage = ChatMessage.bot(botReply);
          _messages = [..._messages, botMessage];
          emit(ChatLoaded(messages: _messages));
        } else {
          emit(
            ChatError(
              message: 'Failed to send message: ${response.statusCode}',
            ),
          );
        }
      }
    } catch (e) {
      log('Chat error: $e');
      emit(ChatError(message: e.toString()));
    }
  }

  



  void clearMessages() {
  _messages = [];
  emit(ChatLoaded(messages: _messages));
}

void clearError() {
  if (state is ChatError) {
    emit(ChatLoaded(messages: _messages));
  }
}
}

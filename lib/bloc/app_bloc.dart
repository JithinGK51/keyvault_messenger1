import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../models/shortcut_key.dart';
import '../models/chat_message.dart';
import '../services/storage_service.dart';

// Events
abstract class AppEvent extends Equatable {
  const AppEvent();

  @override
  List<Object?> get props => [];
}

class AppInitialized extends AppEvent {}

class ShortcutKeyAdded extends AppEvent {
  final ShortcutKey shortcutKey;

  const ShortcutKeyAdded(this.shortcutKey);

  @override
  List<Object?> get props => [shortcutKey];
}

class ShortcutKeyUpdated extends AppEvent {
  final ShortcutKey shortcutKey;

  const ShortcutKeyUpdated(this.shortcutKey);

  @override
  List<Object?> get props => [shortcutKey];
}

class ShortcutKeyDeleted extends AppEvent {
  final String shortcutKeyId;

  const ShortcutKeyDeleted(this.shortcutKeyId);

  @override
  List<Object?> get props => [shortcutKeyId];
}

class ShortcutKeysSearched extends AppEvent {
  final String query;

  const ShortcutKeysSearched(this.query);

  @override
  List<Object?> get props => [query];
}

class ChatMessageAdded extends AppEvent {
  final ChatMessage message;

  const ChatMessageAdded(this.message);

  @override
  List<Object?> get props => [message];
}

class ChatMessagesCleared extends AppEvent {}

class AllDataCleared extends AppEvent {}

class DataImported extends AppEvent {}

// States
abstract class AppState extends Equatable {
  const AppState();

  @override
  List<Object?> get props => [];
}

class AppInitial extends AppState {}

class AppLoading extends AppState {}

class AppLoaded extends AppState {
  final List<ShortcutKey> shortcutKeys;
  final List<ChatMessage> chatMessages;
  final List<ShortcutKey> searchResults;
  final String searchQuery;

  const AppLoaded({
    required this.shortcutKeys,
    required this.chatMessages,
    this.searchResults = const [],
    this.searchQuery = '',
  });

  @override
  List<Object?> get props => [
    shortcutKeys,
    chatMessages,
    searchResults,
    searchQuery,
  ];

  AppLoaded copyWith({
    List<ShortcutKey>? shortcutKeys,
    List<ChatMessage>? chatMessages,
    List<ShortcutKey>? searchResults,
    String? searchQuery,
  }) {
    return AppLoaded(
      shortcutKeys: shortcutKeys ?? this.shortcutKeys,
      chatMessages: chatMessages ?? this.chatMessages,
      searchResults: searchResults ?? this.searchResults,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

class AppError extends AppState {
  final String message;

  const AppError(this.message);

  @override
  List<Object?> get props => [message];
}

// BLoC
class AppBloc extends Bloc<AppEvent, AppState> {
  AppBloc() : super(AppInitial()) {
    on<AppInitialized>(_onAppInitialized);
    on<ShortcutKeyAdded>(_onShortcutKeyAdded);
    on<ShortcutKeyUpdated>(_onShortcutKeyUpdated);
    on<ShortcutKeyDeleted>(_onShortcutKeyDeleted);
    on<ShortcutKeysSearched>(_onShortcutKeysSearched);
    on<ChatMessageAdded>(_onChatMessageAdded);
    on<ChatMessagesCleared>(_onChatMessagesCleared);
    on<AllDataCleared>(_onAllDataCleared);
    on<DataImported>(_onDataImported);
  }

  Future<void> _onAppInitialized(
    AppInitialized event,
    Emitter<AppState> emit,
  ) async {
    emit(AppLoading());
    try {
      final shortcutKeys = await StorageService.getAllShortcutKeys();
      final chatMessages = await StorageService.getAllChatMessages();
      emit(AppLoaded(shortcutKeys: shortcutKeys, chatMessages: chatMessages));
    } catch (e) {
      emit(AppError('Failed to initialize app: $e'));
    }
  }

  Future<void> _onShortcutKeyAdded(
    ShortcutKeyAdded event,
    Emitter<AppState> emit,
  ) async {
    if (state is AppLoaded) {
      try {
        await StorageService.saveShortcutKey(event.shortcutKey);
        final currentState = state as AppLoaded;
        final updatedShortcutKeys = List<ShortcutKey>.from(
          currentState.shortcutKeys,
        )..add(event.shortcutKey);

        emit(currentState.copyWith(shortcutKeys: updatedShortcutKeys));
      } catch (e) {
        emit(AppError('Failed to add shortcut key: $e'));
      }
    }
  }

  Future<void> _onShortcutKeyUpdated(
    ShortcutKeyUpdated event,
    Emitter<AppState> emit,
  ) async {
    if (state is AppLoaded) {
      try {
        await StorageService.saveShortcutKey(event.shortcutKey);
        final currentState = state as AppLoaded;
        final updatedShortcutKeys =
            currentState.shortcutKeys.map((key) {
              return key.id == event.shortcutKey.id ? event.shortcutKey : key;
            }).toList();

        emit(currentState.copyWith(shortcutKeys: updatedShortcutKeys));
      } catch (e) {
        emit(AppError('Failed to update shortcut key: $e'));
      }
    }
  }

  Future<void> _onShortcutKeyDeleted(
    ShortcutKeyDeleted event,
    Emitter<AppState> emit,
  ) async {
    if (state is AppLoaded) {
      try {
        await StorageService.deleteShortcutKey(event.shortcutKeyId);
        final currentState = state as AppLoaded;
        final updatedShortcutKeys =
            currentState.shortcutKeys
                .where((key) => key.id != event.shortcutKeyId)
                .toList();

        emit(currentState.copyWith(shortcutKeys: updatedShortcutKeys));
      } catch (e) {
        emit(AppError('Failed to delete shortcut key: $e'));
      }
    }
  }

  Future<void> _onShortcutKeysSearched(
    ShortcutKeysSearched event,
    Emitter<AppState> emit,
  ) async {
    if (state is AppLoaded) {
      try {
        final searchResults = await StorageService.searchShortcutKeys(
          event.query,
        );
        final currentState = state as AppLoaded;

        emit(
          currentState.copyWith(
            searchResults: searchResults,
            searchQuery: event.query,
          ),
        );
      } catch (e) {
        emit(AppError('Failed to search shortcut keys: $e'));
      }
    }
  }

  Future<void> _onChatMessageAdded(
    ChatMessageAdded event,
    Emitter<AppState> emit,
  ) async {
    if (state is AppLoaded) {
      try {
        await StorageService.saveChatMessage(event.message);
        final currentState = state as AppLoaded;
        final updatedChatMessages = List<ChatMessage>.from(
          currentState.chatMessages,
        )..add(event.message);

        emit(currentState.copyWith(chatMessages: updatedChatMessages));
      } catch (e) {
        emit(AppError('Failed to add chat message: $e'));
      }
    }
  }

  Future<void> _onChatMessagesCleared(
    ChatMessagesCleared event,
    Emitter<AppState> emit,
  ) async {
    if (state is AppLoaded) {
      try {
        await StorageService.clearAllChatMessages();
        final currentState = state as AppLoaded;

        emit(currentState.copyWith(chatMessages: []));
      } catch (e) {
        emit(AppError('Failed to clear chat messages: $e'));
      }
    }
  }

  Future<void> _onAllDataCleared(
    AllDataCleared event,
    Emitter<AppState> emit,
  ) async {
    if (state is AppLoaded) {
      try {
        await StorageService.clearAllData();
        final currentState = state as AppLoaded;

        emit(
          currentState.copyWith(
            shortcutKeys: [],
            chatMessages: [],
            searchResults: [],
            searchQuery: '',
          ),
        );
      } catch (e) {
        emit(AppError('Failed to clear all data: $e'));
      }
    }
  }

  Future<void> _onDataImported(
    DataImported event,
    Emitter<AppState> emit,
  ) async {
    if (state is AppLoaded) {
      try {
        final shortcutKeys = await StorageService.getAllShortcutKeys();
        final chatMessages = await StorageService.getAllChatMessages();
        final currentState = state as AppLoaded;

        emit(
          currentState.copyWith(
            shortcutKeys: shortcutKeys,
            chatMessages: chatMessages,
          ),
        );
      } catch (e) {
        emit(AppError('Failed to refresh data after import: $e'));
      }
    }
  }
}

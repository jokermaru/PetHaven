// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(chatRepository)
final chatRepositoryProvider = ChatRepositoryProvider._();

final class ChatRepositoryProvider
    extends $FunctionalProvider<ChatRepository, ChatRepository, ChatRepository>
    with $Provider<ChatRepository> {
  ChatRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'chatRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$chatRepositoryHash();

  @$internal
  @override
  $ProviderElement<ChatRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ChatRepository create(Ref ref) {
    return chatRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ChatRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ChatRepository>(value),
    );
  }
}

String _$chatRepositoryHash() => r'c3595f81acd18fd6d41aef1f80149df8fa812820';

@ProviderFor(chatContacts)
final chatContactsProvider = ChatContactsProvider._();

final class ChatContactsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ChatContact>>,
          List<ChatContact>,
          FutureOr<List<ChatContact>>
        >
    with
        $FutureModifier<List<ChatContact>>,
        $FutureProvider<List<ChatContact>> {
  ChatContactsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'chatContactsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$chatContactsHash();

  @$internal
  @override
  $FutureProviderElement<List<ChatContact>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<ChatContact>> create(Ref ref) {
    return chatContacts(ref);
  }
}

String _$chatContactsHash() => r'306b17bd3493e573e936cc09a9fa2a399652b3cc';

@ProviderFor(conversationDetail)
final conversationDetailProvider = ConversationDetailFamily._();

final class ConversationDetailProvider
    extends
        $FunctionalProvider<
          AsyncValue<Conversation>,
          Conversation,
          FutureOr<Conversation>
        >
    with $FutureModifier<Conversation>, $FutureProvider<Conversation> {
  ConversationDetailProvider._({
    required ConversationDetailFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'conversationDetailProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$conversationDetailHash();

  @override
  String toString() {
    return r'conversationDetailProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Conversation> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Conversation> create(Ref ref) {
    final argument = this.argument as int;
    return conversationDetail(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ConversationDetailProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$conversationDetailHash() =>
    r'fd948b6de26338137e29ca97fb0ee3189dfc3d1a';

final class ConversationDetailFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Conversation>, int> {
  ConversationDetailFamily._()
    : super(
        retry: null,
        name: r'conversationDetailProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ConversationDetailProvider call(int conversationId) =>
      ConversationDetailProvider._(argument: conversationId, from: this);

  @override
  String toString() => r'conversationDetailProvider';
}

@ProviderFor(ActiveChatConversationId)
final activeChatConversationIdProvider = ActiveChatConversationIdProvider._();

final class ActiveChatConversationIdProvider
    extends $NotifierProvider<ActiveChatConversationId, int?> {
  ActiveChatConversationIdProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'activeChatConversationIdProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$activeChatConversationIdHash();

  @$internal
  @override
  ActiveChatConversationId create() => ActiveChatConversationId();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int?>(value),
    );
  }
}

String _$activeChatConversationIdHash() =>
    r'04f3e42f546ee1789a549a3b6bad65d6459cdef2';

abstract class _$ActiveChatConversationId extends $Notifier<int?> {
  int? build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<int?, int?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int?, int?>,
              int?,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}

@ProviderFor(Conversations)
final conversationsProvider = ConversationsProvider._();

final class ConversationsProvider
    extends $AsyncNotifierProvider<Conversations, List<Conversation>> {
  ConversationsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'conversationsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$conversationsHash();

  @$internal
  @override
  Conversations create() => Conversations();
}

String _$conversationsHash() => r'0e5d790b05b60f7ec4068dd7c5956530864b364d';

abstract class _$Conversations extends $AsyncNotifier<List<Conversation>> {
  FutureOr<List<Conversation>> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<List<Conversation>>, List<Conversation>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<Conversation>>, List<Conversation>>,
              AsyncValue<List<Conversation>>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}

/// Keeps inbox websocket subscriptions alive for the whole authenticated session.

@ProviderFor(chatInboxSync)
final chatInboxSyncProvider = ChatInboxSyncProvider._();

/// Keeps inbox websocket subscriptions alive for the whole authenticated session.

final class ChatInboxSyncProvider extends $FunctionalProvider<void, void, void>
    with $Provider<void> {
  /// Keeps inbox websocket subscriptions alive for the whole authenticated session.
  ChatInboxSyncProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'chatInboxSyncProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$chatInboxSyncHash();

  @$internal
  @override
  $ProviderElement<void> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  void create(Ref ref) {
    return chatInboxSync(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$chatInboxSyncHash() => r'fae80304452769cb47602ee27f543154b4a939a2';

@ProviderFor(totalUnreadCount)
final totalUnreadCountProvider = TotalUnreadCountProvider._();

final class TotalUnreadCountProvider extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  TotalUnreadCountProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'totalUnreadCountProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$totalUnreadCountHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return totalUnreadCount(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$totalUnreadCountHash() => r'0642fcf91a65bda6e090560db0a6f7e284f97ecf';

@ProviderFor(ConversationMessages)
final conversationMessagesProvider = ConversationMessagesFamily._();

final class ConversationMessagesProvider
    extends
        $AsyncNotifierProvider<ConversationMessages, ConversationThreadState> {
  ConversationMessagesProvider._({
    required ConversationMessagesFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'conversationMessagesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$conversationMessagesHash();

  @override
  String toString() {
    return r'conversationMessagesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  ConversationMessages create() => ConversationMessages();

  @override
  bool operator ==(Object other) {
    return other is ConversationMessagesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$conversationMessagesHash() =>
    r'1cc4f7181969a4c13d4f198d1adc3f55295c89a1';

final class ConversationMessagesFamily extends $Family
    with
        $ClassFamilyOverride<
          ConversationMessages,
          AsyncValue<ConversationThreadState>,
          ConversationThreadState,
          FutureOr<ConversationThreadState>,
          int
        > {
  ConversationMessagesFamily._()
    : super(
        retry: null,
        name: r'conversationMessagesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ConversationMessagesProvider call(int conversationId) =>
      ConversationMessagesProvider._(argument: conversationId, from: this);

  @override
  String toString() => r'conversationMessagesProvider';
}

abstract class _$ConversationMessages
    extends $AsyncNotifier<ConversationThreadState> {
  late final _$args = ref.$arg as int;
  int get conversationId => _$args;

  FutureOr<ConversationThreadState> build(int conversationId);
  @$mustCallSuper
  @override
  void runBuild() {
    final ref =
        this.ref
            as $Ref<
              AsyncValue<ConversationThreadState>,
              ConversationThreadState
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<ConversationThreadState>,
                ConversationThreadState
              >,
              AsyncValue<ConversationThreadState>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, () => build(_$args));
  }
}

@ProviderFor(ChatMutations)
final chatMutationsProvider = ChatMutationsProvider._();

final class ChatMutationsProvider
    extends $AsyncNotifierProvider<ChatMutations, void> {
  ChatMutationsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'chatMutationsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$chatMutationsHash();

  @$internal
  @override
  ChatMutations create() => ChatMutations();
}

String _$chatMutationsHash() => r'9af8592ad4f6fbb9a2c7e26856ae10e6c5d0c89a';

abstract class _$ChatMutations extends $AsyncNotifier<void> {
  FutureOr<void> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<AsyncValue<void>, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<void>, void>,
              AsyncValue<void>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}

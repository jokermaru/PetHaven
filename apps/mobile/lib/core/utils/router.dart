import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/pet.dart';
import '../../presentation/pages/auth/login_page.dart';
import '../../presentation/pages/auth/register_page.dart';
import '../../presentation/pages/chat/conversation_detail_page.dart';
import '../../presentation/pages/chat/conversation_list_page.dart';
import '../../presentation/pages/chat/new_conversation_page.dart';
import '../../presentation/pages/community/post_detail_page.dart';
import '../../presentation/pages/pet/pet_form_page.dart';
import '../../presentation/pages/profile/edit_profile_page.dart';
import '../../presentation/widgets/common/scaffold_with_nav_bar.dart';

part 'router.g.dart';

@Riverpod(keepAlive: true)
GoRouter router(Ref ref) {
  return GoRouter(
    initialLocation: '/home',
    routes: [
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/register',
        name: 'register',
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: '/home',
        name: 'home',
        builder: (context, state) => const ScaffoldWithNavBar(initialIndex: 0),
      ),
      GoRoute(
        path: '/discover',
        name: 'discover',
        builder: (context, state) => const ScaffoldWithNavBar(initialIndex: 1),
      ),
      GoRoute(
        path: '/community',
        name: 'community',
        builder: (context, state) => const ScaffoldWithNavBar(initialIndex: 2),
      ),
      GoRoute(
        path: '/community/posts/:id',
        name: 'community.post',
        builder: (context, state) =>
            PostDetailPage(postId: int.parse(state.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/chat',
        name: 'chat',
        builder: (context, state) => const ConversationListPage(),
      ),
      GoRoute(
        path: '/chat/new',
        name: 'chat.new',
        builder: (context, state) => const NewConversationPage(),
      ),
      GoRoute(
        path: '/chat/:id',
        name: 'chat.detail',
        builder: (context, state) => ConversationDetailPage(
          conversationId: int.parse(state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/pets/new',
        name: 'pets.new',
        builder: (context, state) => const PetFormPage(),
      ),
      GoRoute(
        path: '/pets/:id/edit',
        name: 'pets.edit',
        builder: (context, state) => PetFormPage(
          petId: int.parse(state.pathParameters['id']!),
          initialPet: state.extra is Pet ? state.extra as Pet : null,
        ),
      ),
      GoRoute(
        path: '/profile',
        name: 'profile',
        builder: (context, state) => const ScaffoldWithNavBar(initialIndex: 3),
      ),
      GoRoute(
        path: '/profile/edit',
        name: 'profile.edit',
        builder: (context, state) => const EditProfilePage(),
      ),
    ],
  );
}

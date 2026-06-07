import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../presentation/providers/auth_provider.dart';
import '../../presentation/providers/chat_provider.dart';
import '../../domain/entities/pet.dart';
import '../../features/onboarding/add_pet_screen.dart';
import '../../features/onboarding/address_screen.dart';
import '../../features/onboarding/personal_details_screen.dart';
import '../../features/onboarding/role_selection_screen.dart';
import '../../features/onboarding/signup_screen.dart';
import '../../presentation/pages/auth/login_page.dart';
import '../../presentation/pages/auth/register_page.dart';
import '../../domain/entities/user.dart';
import '../../presentation/pages/chat/conversation_detail_page.dart';
import '../../presentation/pages/chat/conversation_list_page.dart';
import '../../presentation/pages/chat/new_conversation_page.dart';
import '../../presentation/pages/discover/discover_page.dart';
import '../../presentation/pages/home/home_page.dart';
import '../../presentation/pages/landing/landing_page.dart';
import '../../presentation/pages/organization/organization_page.dart';
import '../../presentation/pages/organization/post_detail_page.dart';
import '../../presentation/pages/pet/pet_form_page.dart';
import '../../presentation/pages/pet/pets_page.dart';
import '../../presentation/pages/profile/change_password_page.dart';
import '../../presentation/pages/profile/edit_profile_page.dart';
import '../../presentation/pages/profile/profile_page.dart';
import '../../presentation/widgets/common/scaffold_with_nav_bar.dart';

part 'router.g.dart';

bool _isPublicRoute(String location) {
  return location == '/' ||
      location == '/login' ||
      location == '/register' ||
      location.startsWith('/onboarding');
}

String? _authRedirect(Ref ref, GoRouterState state) {
  final auth = ref.read(authProvider);

  if (auth.isLoading) {
    return null;
  }

  final isLoggedIn = auth.value != null;
  final isPublic = _isPublicRoute(state.matchedLocation);

  if (!isLoggedIn && !isPublic) {
    return '/';
  }

  return null;
}

@Riverpod(keepAlive: true)
GoRouter router(Ref ref) {
  ref.watch(authProvider);
  ref.watch(chatInboxSyncProvider);

  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) => _authRedirect(ref, state),
    routes: [
      GoRoute(
        path: '/',
        name: 'landing',
        builder: (context, state) => const LandingPage(),
      ),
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
        path: '/onboarding/role',
        name: 'onboarding.role',
        builder: (context, state) => const RoleSelectionScreen(),
      ),
      GoRoute(
        path: '/onboarding/address',
        name: 'onboarding.address',
        builder: (context, state) => const AddressScreen(),
      ),
      GoRoute(
        path: '/onboarding/pet',
        name: 'onboarding.pet',
        builder: (context, state) => const AddPetScreen(),
      ),
      GoRoute(
        path: '/onboarding/signup',
        name: 'onboarding.signup',
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(
        path: '/onboarding/details',
        name: 'onboarding.details',
        builder: (context, state) => const PersonalDetailsScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            ScaffoldWithNavBar(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                name: 'home',
                builder: (context, state) => const HomePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/discover',
                name: 'discover',
                builder: (context, state) => const DiscoverPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/pets',
                name: 'pets',
                builder: (context, state) => const PetsPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/organization',
                name: 'organization',
                builder: (context, state) => const OrganizationPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                name: 'profile',
                builder: (context, state) => const ProfilePage(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/organization/posts/:id',
        name: 'organization.post',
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
          initialParticipant: state.extra is User ? state.extra as User : null,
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
        path: '/profile/edit',
        name: 'profile.edit',
        builder: (context, state) => const EditProfilePage(),
      ),
      GoRoute(
        path: '/profile/change-password',
        name: 'profile.change-password',
        builder: (context, state) => const ChangePasswordPage(),
      ),
    ],
  );
}

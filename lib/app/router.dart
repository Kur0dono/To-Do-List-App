import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/todos/presentation/home_screen.dart';
import '../features/todos/presentation/todo_detail_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const HomeScreen(),
        // Nested under '/', so Back from details always returns to Home.
        routes: [
          GoRoute(
            path: 'todos/:id',
            builder: (context, state) =>
                TodoDetailScreen(id: state.pathParameters['id']!),
          ),
        ],
      ),
    ],
  );
});

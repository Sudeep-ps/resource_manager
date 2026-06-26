import 'package:flutter/material.dart';

import '../features/allocation/allocation_page.dart';
import '../features/home/home_page.dart';
import '../features/project/project_detail_page.dart';
import '../features/project/project_page.dart';
import '../features/resource/resource_detail_page.dart';
import '../features/resource/resource_page.dart';

class AppRoute {
  static const home = '/';
  static const resources = '/resources';
  static const resourceDetail = '/resources/detail';
  static const projects = '/projects';
  static const projectDetail = '/projects/detail';
  static const allocation = '/allocation';
}

class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoute.home:
        return MaterialPageRoute(builder: (_) => const HomePage());
      case AppRoute.resources:
        return MaterialPageRoute(builder: (_) => const ResourcePage());
      case AppRoute.projects:
        return MaterialPageRoute(builder: (_) => const ProjectPage());
      case AppRoute.allocation:
        return MaterialPageRoute(builder: (_) => const AllocationPage());
      case AppRoute.resourceDetail:
        final resourceId = settings.arguments as String;
        return MaterialPageRoute(
          builder: (_) => ResourceDetailPage(resourceId: resourceId),
        );
      case AppRoute.projectDetail:
        final projectId = settings.arguments as String;
        return MaterialPageRoute(
          builder: (_) => ProjectDetailPage(projectId: projectId),
        );
      default:
        return MaterialPageRoute(builder: (_) => const HomePage());
    }
  }
}

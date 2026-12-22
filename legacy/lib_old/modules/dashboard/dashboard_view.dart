import 'package:bhavapp/modules/more/socialmedia/followUsOnSocialMedia.dart';
import 'package:bhavapp/modules/yatras/myRegistrations_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../shared/AppConstants.dart';
import '../../widgets/AppBottomSheet.dart';
import '../home/home_view.dart';
import '../login/login_view.dart';

class DashboardView extends StatefulWidget {
  const DashboardView({super.key});

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  int selectedIndex = 0;
  final List<Widget> pages = const [
    HomeView(),
    MyRegistrationsView(),
    SocialMediaLinksPage(),
  ];

  final List<String> drawerTitles = const ["Home", "My Registrations", "Contact Us"];

  final AuthState _auth = Get.find<AuthState>();

  void onItemTapped(int index) {
    if (index == 1 && !_auth.isLoggedIn.value) {
      _showLogin();
      return;
    }
    setState(() => selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(drawerTitles[selectedIndex]),
        actions: [
          Obx(() => Visibility(
            visible: _auth.isLoggedIn.value,
            child: IconButton(
              icon: const Icon(Icons.logout_outlined),
              onPressed: () => _auth.setLoggedIn(false),
            ),
          )),
        ],
      ),
      body: pages[selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        onTap: onItemTapped,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.list_alt_outlined), label: 'My Registrations'),
          BottomNavigationBarItem(icon: Icon(Icons.support_agent_outlined), label: 'Contact Us'),
        ],
      ),
    );
  }

  void _showLogin() {
    AppBottomSheet.show(context, title: "Login", child: const LoginView());
  }
}

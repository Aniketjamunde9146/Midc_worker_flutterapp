import 'package:flutter/material.dart';
import 'package:midcworker/helpers/app_colors.dart';
import 'package:midcworker/screens/profile/profile_screen.dart'; // Ensure path is correct

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  // 1. All pages are now linked here
  final List<Widget> _pages = [
    // Index 0: Home
    // SingleChildScrollView(
    //   physics: const BouncingScrollPhysics(),
    //   child: const Column(children: [
    //     HomeHeader()
        
    //     ]),
    // ),

   const Center(child: Text("Home Screen", style: TextStyle(fontSize: 24))),
    
    // Index 1: Search
    const Center(child: Text("Search Screen", style: TextStyle(fontSize: 24))),

    // Index 2: Post (The special middle button)
    const Center(child: Text("Post Screen", style: TextStyle(fontSize: 24))),

    // Index 3: Nearby
    const Center(child: Text("Nearby Screen", style: TextStyle(fontSize: 24))),

    // Index 4: Profile
    const ProfileScreen(), 
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      // Display the selected page from the list above
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _navItem(0, "Home", "assets/icons/home.png"),
          _navItem(1, "Search", "assets/icons/search.png"),
          _navItem(2, "Post", "assets/icons/add.png"),
          _navItem(3, "Nearby", "assets/icons/loca.png"),
          _navItem(4, "Profile", "assets/icons/profile.png"),
        ],
      ),
    );
  }

  Widget _navItem(int index, String label, String iconPath) {
    bool isSelected = _selectedIndex == index;
    Color activeColor = AppColors.primaryBlue;
    Color inactiveColor = Colors.grey.shade400;

    return GestureDetector(
      onTap: () => setState(() => _selectedIndex = index),
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            iconPath,
            height: 24,
            color: isSelected ? activeColor : inactiveColor,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              color: isSelected ? activeColor : inactiveColor,
            ),
          ),
        ],
      ),
    );
  }
}
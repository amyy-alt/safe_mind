import 'package:flutter/material.dart';
import 'package:safemind/screens/soignant/map.dart';
import 'package:safemind/screens/medecin.dart';
import 'package:safemind/screens/soignant/medicine_form.dart';
import 'package:safemind/screens/soignant/tasks.dart';
import 'package:safemind/screens/contact_page.dart';   // ✅ Chat
import 'package:safemind/screens/my_code.dart';   // ✅ Mon Code
import 'package:safemind/services/auth/auth_service.dart';

class Caregiver extends StatefulWidget {
  final String diseaseType;
  const Caregiver({super.key, required this.diseaseType});

  @override
  State<Caregiver> createState() => _CaregiverState();
}

class _CaregiverState extends State<Caregiver> {
  int _selectedNav = 0;
  final PageController _pageController = PageController();
  int _currentPage = 0;
  final authService = AuthService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      drawer: _buildDrawer(),           // ✅ Drawer ajouté
      resizeToAvoidBottomInset: false,
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                child: GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  crossAxisSpacing: 20,
                  mainAxisSpacing: 20,
                  children: [
                    _buildGridItem(
                      'assets/check_list.png',
                      "Suivi quotidien",
                      const Color(0xFFF9F5C0),
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const CaregiverAddTasks())),
                    ),
                    _buildGridItem(
                      'assets/doctor.png',
                      "Médecin",
                      const Color(0xFFF9C5C0),
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const Medecin())),
                    ),
                    _buildGridItem(
                      'assets/m.png',
                      "Médicaments",
                      const Color(0xFF94B3FF),
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) =>
                              MedicineForm(diseaseType: widget.diseaseType))),
                    ),
                    _buildGridItem(
                      'assets/maps.png',
                      "Localisation",
                      const Color(0xFFC5FFD5),
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) =>
                              const  MyCodePage())),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  // ══════════════════════════════════════════════════════
  // DRAWER ✅
  // ══════════════════════════════════════════════════════

  Widget _buildDrawer() {
    return Drawer(
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF419AFF), Color(0xFF6CB4FF)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 20),

              // ── Header ──────────────────────────────
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.health_and_safety, color: Colors.white, size: 32),
                    SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('SafeMind',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold)),
                        Text('Soignant',
                            style: TextStyle(color: Colors.white70, fontSize: 12)),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              // ── Mon Code ✅ ──────────────────────────
              _drawerItem(Icons.badge_outlined, "Mon Code", () {
                Navigator.pop(context);
                Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const MyCodePage()));
              }),

              // ── Messages ✅ ─────────────────────────
              _drawerItem(Icons.chat_bubble_outline, "Messages", () {
                Navigator.pop(context);
                Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const ContactsPage()));
              }),

              // ── Carte ───────────────────────────────
              _drawerItem(Icons.map_outlined, "Carte", () {
                Navigator.pop(context);
                Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const MyCodePage()));
              }),

              const Spacer(),

              // ── Déconnexion ──────────────────────────
              _drawerItem(Icons.logout_rounded, "Déconnexion", () async {
                await authService.signOut();
              }, isLogout: true),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _drawerItem(IconData icon, String title, VoidCallback onTap,
      {bool isLogout = false}) {
    return ListTile(
      leading: Icon(icon,
          color: isLogout ? Colors.red[200] : Colors.white, size: 26),
      title: Text(
        title,
        style: TextStyle(
          color: isLogout ? Colors.red[200] : Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
      onTap: onTap,
    );
  }

  // ══════════════════════════════════════════════════════
  // HEADER
  // ══════════════════════════════════════════════════════

  Widget _buildHeader() {
    return Builder(
      builder: (context) => Container(
        padding: const EdgeInsets.only(top: 50, bottom: 20),
        decoration: const BoxDecoration(
          color: Color(0xFF419AFF),
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(50),
            bottomRight: Radius.circular(50),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // ── Bouton menu drawer ✅ ────────────
                  GestureDetector(
                    onTap: () => Scaffold.of(context).openDrawer(),
                    child: const Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: Colors.white24,
                          child: Icon(Icons.menu, color: Colors.white),
                        ),
                        SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Soignant",
                                style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18)),
                            Text("Appuyez pour le menu",
                                style: TextStyle(
                                    color: Colors.white70, fontSize: 12)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // ── Bouton chat rapide ✅ ────────────
                  GestureDetector(
                    onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const ContactsPage())),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.chat_bubble_outline,
                          color: Colors.white, size: 24),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 15),

            // ── Banner ──────────────────────────────
            SizedBox(
              height: 180,
              child: PageView(
                controller: _pageController,
                onPageChanged: (i) => setState(() => _currentPage = i),
                children: [
                  _buildBanner('assets/bleu.png'),
                  _buildBanner('assets/green.png'),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // ── Dots ────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                  2, (i) => _buildDot(i == _currentPage)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBanner(String imagePath) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Image.asset(
          imagePath,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(Icons.image, color: Colors.white, size: 48),
          ),
        ),
      ),
    );
  }

  Widget _buildDot(bool isActive) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      height: 8,
      width: isActive ? 22 : 8,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: isActive ? Colors.white : Colors.white38,
      ),
    );
  }

  // ══════════════════════════════════════════════════════
  // GRID ITEM
  // ══════════════════════════════════════════════════════

  Widget _buildGridItem(String image, String title, Color color,
      {VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(25),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 5,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Image.asset(
                image,
                height: 65,
                errorBuilder: (_, __, ___) =>
                    const Icon(Icons.broken_image, size: 48, color: Colors.grey),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  // ══════════════════════════════════════════════════════
  // BOTTOM NAV ✅ مصلح
  // ══════════════════════════════════════════════════════

  Widget _buildBottomNav() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 25),
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF2D2D2D),
        borderRadius: BorderRadius.circular(35),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _navItem(Icons.home_outlined, 0, onTap: () {}),
          _navItem(Icons.chat_bubble_outline, 1,    // ✅ Chat
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const ContactsPage()))),
          _navItem(Icons.badge_outlined, 2,          // ✅ Mon Code
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const MyCodePage()))),
        ],
      ),
    );
  }

  Widget _navItem(IconData icon, int index, {required VoidCallback onTap}) {
    final bool isSelected = _selectedNav == index;
    return GestureDetector(
      onTap: () {
        setState(() => _selectedNav = index);
        onTap();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? Colors.blue.withOpacity(0.2)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Icon(
          icon,
          size: 28,
          color: isSelected ? Colors.blue[200] : Colors.white54,
        ),
      ),
    );
  }
}
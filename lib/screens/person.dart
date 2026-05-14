import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:safemind/screens/patient/home.dart';
import 'package:safemind/screens/soignant/caregiver.dart';
import 'package:safemind/screens/medecin/Doctor_Registration.dart';
import 'package:safemind/screens/medecin/dashboard.dart';

// ═══════════════════════════════════════════════════════
// Page de sélection du rôle — SafeMind
// Redirige vers la bonne page selon le rôle choisi
// ═══════════════════════════════════════════════════════

class Person extends StatefulWidget {
  const Person({super.key});

  @override
  State<Person> createState() => _PersonState();
}

class _PersonState extends State<Person> {
  final _supabase = Supabase.instance.client;
  bool _isLoading = false;

  // ══════════════════════════════════════════════════════
  // SÉLECTION DU RÔLE
  // ══════════════════════════════════════════════════════

  Future<void> setRole(BuildContext context, String role) async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    setState(() => _isLoading = true);

    try {
      // 1. Mettre à jour le rôle dans la base de données
      await _supabase
          .from('users')
          .update({'role': role})
          .eq('id', user.id);

      if (!context.mounted) return;

      // 2. Rediriger selon le rôle
      if (role == 'patient') {
        // ── Patient ─────────────────────────────────
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => Home()),
        );

      } else if (role == 'doctor') {
        // ── Médecin ─────────────────────────────────
        // Vérifier si le médecin a déjà rempli son profil
        final medecinData = await _supabase
            .from('doctors')
            .select('id')
            .eq('id', user.id)
            .maybeSingle();

        if (!context.mounted) return;

        if (medecinData != null) {
          // Profil déjà créé → Dashboard
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
                builder: (_) => const MedecinDashboardPage()),
          );
        } else {
          // Nouveau médecin → Formulaire d'inscription
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
                builder: (_) => const MedecinRegistrationPage()),
          );
        }

      } else if (role == 'caregiver') {
        // ── Aide soignant ────────────────────────────
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
              builder: (_) =>
                  const Caregiver(diseaseType: 'Alzheimer')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Erreur: $e'),
          backgroundColor: Colors.red.shade600,
          behavior: SnackBarBehavior.floating,
        ));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ══════════════════════════════════════════════════════
  // BUILD
  // ══════════════════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      body: Stack(
        children: [
          // ── Fond dégradé ────────────────────────────
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xffB7BCC0), Color(0xff559ACA)],
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  SizedBox(height: screenHeight * 0.05),

                  // ── Titre ──────────────────────────
                  const Text(
                    "Qui êtes-vous ?",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    "Sélectionnez votre profil pour commencer",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 30),

                  // ── Contenu ────────────────────────
                  Expanded(
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        // ── Fond blanc arrondi ────────
                        Positioned.fill(
                          top: 70,
                          child: Container(
                            decoration: const BoxDecoration(
                              image: DecorationImage(
                                image: AssetImage("assets/pngtree.jpg"),
                                fit: BoxFit.cover,
                              ),
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(50),
                                topRight: Radius.circular(50),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black26,
                                  blurRadius: 15,
                                  offset: Offset(0, -5),
                                )
                              ],
                            ),
                          ),
                        ),

                        // ── Image décorative ──────────
                        Positioned(
                          top: -40,
                          right: 20,
                          child: SizedBox(
                            height: screenHeight * 0.20,
                            child: Image.asset(
                              "assets/int.png",
                              fit: BoxFit.contain,
                              errorBuilder: (_, __, ___) =>
                                  const SizedBox(),
                            ),
                          ),
                        ),

                        // ── Boutons ───────────────────
                        Positioned(
                          top: 140,
                          left: 30,
                          right: 30,
                          bottom: 60,
                          child: Column(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              // ✅ MÉDECIN → doctor
                              buildButton(
                                "MÉDECIN",
                                Icons.medical_services_outlined,
                                const Color(0xFF6C63FF),
                                () => setRole(context, "doctor"),     
                                ),

                              // ✅ PATIENT → patient
                              buildButton(
                                "PATIENT",
                                Icons.personal_injury_outlined,
                                const Color(0xFF0EA5E9),
                                () => setRole(context, "patient"),
                              ),

                              // ✅ AIDE SOIGNANT → caregiver
                              buildButton(
                                "AIDE SOIGNANT",
                                Icons.support_agent_outlined,
                                const Color(0xFF10B981),
                                () => setRole(context, "caregiver"),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Indicateur de chargement ────────────────
          if (_isLoading)
            Container(
              color: Colors.black38,
              child: const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }

  // ══════════════════════════════════════════════════════
  // WIDGET BOUTON
  // ══════════════════════════════════════════════════════

  Widget buildButton(
    String text,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: _isLoading ? null : onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 24),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.95),
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              blurRadius: 12,
              color: Colors.black.withOpacity(0.1),
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Row(
          children: [
            // ── Icône colorée ────────────────────────
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 16),
            // ── Texte ────────────────────────────────
            Expanded(
              child: Text(
                text,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: Colors.black87,
                  letterSpacing: 1.5,
                ),
              ),
            ),
            Icon(Icons.arrow_forward_ios,
                color: Colors.grey.shade400, size: 18),
          ],
        ),
      ),
    );
  }
}
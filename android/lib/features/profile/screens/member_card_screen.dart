import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/auth/app_session.dart';
import '../../../core/theme/app_colors.dart';

class MemberCardPage extends StatefulWidget {
  final String? name;
  final String? nomorAnggota;
  final String? dojo;
  final String? status;
  final String? tingkatan;
  final String? photoUrl;

  const MemberCardPage({
    super.key,
    this.name,
    this.nomorAnggota,
    this.dojo,
    this.status,
    this.tingkatan,
    this.photoUrl,
  });

  @override
  State<MemberCardPage> createState() => _MemberCardPageState();
}

class _MemberCardPageState extends State<MemberCardPage> {
  @override
  void initState() {
    super.initState();
    // Secara otomatis memutar layar HP ke Landscape saat masuk halaman e-KTA (hanya untuk mobile)
    if (!kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS)) {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeRight,
        DeviceOrientation.landscapeLeft,
      ]);
    }
  }

  @override
  void dispose() {
    // Mengembalikan orientasi layar HP ke Portrait vertikal saat keluar (hanya mobile)
    if (!kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS)) {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
      ]);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Ambil data dinamis dari sesi login jika tersedia
    final String name = widget.name?.toUpperCase() ?? AppSession.currentUserName?.toUpperCase() ?? 'ANDI PRATAMA';
    final String nomorAnggota = widget.nomorAnggota ?? AppSession.currentUserId ?? 'INKAI-PSR-2024-01234';
    final String dojo = widget.dojo?.toUpperCase() ?? AppSession.currentDojoName?.toUpperCase() ?? 'DOJO GIRI WIJAYA';
    final String status = widget.status?.toUpperCase() ?? (AppSession.currentRole != null 
        ? AppSession.roleLabel(AppSession.role).toUpperCase() 
        : 'ATLET');
    final String tingkatan = widget.tingkatan?.toUpperCase() ?? '2 KYU (COKELAT)';
    final String defaultPhoto = 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&q=80&w=300';
    final String photo = widget.photoUrl != null && widget.photoUrl!.isNotEmpty ? widget.photoUrl! : defaultPhoto;

    return Scaffold(
      backgroundColor: const Color(0xff1E1E1E), // Dark premium background
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200), // Max constraint untuk Desktop
              child: Row(
                children: [
                  // === BAGIAN KIRI: KARTU E-KTA PREMIUM (LANDSCAPE) ===
                  Expanded(
                    flex: 8,
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.contain, // Otomatis menyesuaikan ukuran kartu
                        child: Container(
                          width: 900,
                          height: 560,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(24),
                            color: Colors.white,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.6),
                                blurRadius: 35,
                                offset: const Offset(0, 18),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(24),
                            child: Stack(
                              children: [
                                // 1. Watermarks Siluet Karate & Kanji
                                Positioned(
                                  right: 15,
                                  bottom: 25,
                                  child: Icon(
                                    Icons.sports_martial_arts,
                                    size: 340,
                                    color: Colors.black.withValues(alpha: 0.035),
                                  ),
                                ),
                                Positioned(
                                  right: 50,
                                  top: 100,
                                  child: Text(
                                    '空\n手\n道',
                                    style: TextStyle(
                                      fontSize: 76,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.black.withValues(alpha: 0.035),
                                      height: 1.15,
                                      letterSpacing: 2,
                                    ),
                                  ),
                                ),

                                // 2. Custom Painter untuk Sudut Miring Geometris (Hitam & Emas)
                                Positioned.fill(
                                  child: CustomPaint(
                                    painter: CardBackgroundPainter(),
                                  ),
                                ),

                                // 3. Konten Utama Landscape Card
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(40, 36, 40, 80),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      // Kolom Data & Identitas
                                      Expanded(
                                        flex: 6,
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            // Header Instansi
                                            Row(
                                              crossAxisAlignment: CrossAxisAlignment.center,
                                              children: [
                                                Container(
                                                  width: 100,
                                                  height: 100,
                                                  decoration: BoxDecoration(
                                                    shape: BoxShape.circle,
                                                    color: Colors.white,
                                                    boxShadow: [
                                                      BoxShadow(
                                                        color: Colors.black.withValues(alpha: 0.15),
                                                        blurRadius: 10,
                                                        offset: const Offset(0, 4),
                                                      ),
                                                    ],
                                                  ),
                                                  child: Padding(
                                                    padding: const EdgeInsets.all(4.0),
                                                    child: Image.asset(
                                                      'assets/images/Logo.png',
                                                      fit: BoxFit.contain,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 20),
                                                Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    const Text(
                                                      'INKAI',
                                                      style: TextStyle(
                                                        fontSize: 54,
                                                        fontWeight: FontWeight.w900,
                                                        color: Colors.black,
                                                        letterSpacing: 2,
                                                        height: 1.0,
                                                      ),
                                                    ),
                                                    const Text(
                                                      'INSTITUT KARATE-DO INDONESIA',
                                                      style: TextStyle(
                                                        fontSize: 14,
                                                        fontWeight: FontWeight.w800,
                                                        color: Colors.black,
                                                        letterSpacing: 0.8,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 2),
                                                    Text(
                                                      'KARATE UNTUK KEPRIBADIAN DAN PRESTASI',
                                                      style: TextStyle(
                                                        fontSize: 11,
                                                        color: Colors.red.shade800,
                                                        fontWeight: FontWeight.w900,
                                                        letterSpacing: 0.5,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 12),
                                            
                                            // Garis Pembatas Emas
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: Container(
                                                    height: 2.5,
                                                    color: const Color(0xFFD4AF37).withValues(alpha: 0.6),
                                                  ),
                                                ),
                                                Container(
                                                  width: 6,
                                                  height: 6,
                                                  decoration: const BoxDecoration(
                                                    shape: BoxShape.circle,
                                                    color: Color(0xFFD4AF37),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 20),

                                            // Label Tipe Kartu Trapesium Miring
                                            ClipPath(
                                              clipper: SlantedClipper(),
                                              child: Container(
                                                padding: const EdgeInsets.fromLTRB(16, 8, 48, 8),
                                                color: Colors.black,
                                                child: const Text(
                                                  'KARTU TANDA ANGGOTA',
                                                  style: TextStyle(
                                                    color: Color(0xFFD4AF37),
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w900,
                                                    letterSpacing: 1.5,
                                                  ),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(height: 20),

                                            // Fields Data Identitas Anggota
                                            _buildMemberField(LucideIcons.user, 'NAMA', name),
                                            _buildMemberField(LucideIcons.contact, 'NOMOR ANGGOTA', nomorAnggota),
                                            _buildMemberField(LucideIcons.award, 'TINGKATAN', tingkatan),
                                            _buildMemberField(LucideIcons.home, 'DOJO', dojo),
                                            _buildMemberField(LucideIcons.shieldAlert, 'STATUS', status),
                                            _buildMemberField(LucideIcons.calendar, 'TANGGAL BERGABUNG', '12 JANUARI 2024'),
                                            _buildMemberField(LucideIcons.shieldCheck, 'BERLAKU HINGGA', '31 DESEMBER 2025'),
                                          ],
                                        ),
                                      ),

                                      const SizedBox(width: 32),

                                      // Kolom Kanan: Foto Profil & QR Code
                                      Expanded(
                                        flex: 3,
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.start,
                                          children: [
                                            const SizedBox(height: 24),
                                            // Frame Foto Profil Atlet
                                            Container(
                                              width: 190,
                                              height: 240,
                                              decoration: BoxDecoration(
                                                borderRadius: BorderRadius.circular(16),
                                                border: Border.all(
                                                  color: const Color(0xFFD4AF37),
                                                  width: 3,
                                                ),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: Colors.black.withValues(alpha: 0.15),
                                                    blurRadius: 15,
                                                    offset: const Offset(0, 6),
                                                  ),
                                                ],
                                              ),
                                              child: ClipRRect(
                                                borderRadius: BorderRadius.circular(13),
                                                child: Image.network(
                                                  photo,
                                                  fit: BoxFit.cover,
                                                  errorBuilder: (_, __, ___) => const Center(
                                                    child: Icon(Icons.person, size: 80, color: Colors.grey),
                                                  ),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(height: 28),

                                            // QR Code & Lencana Verifikasi
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                Container(
                                                  width: 100,
                                                  height: 100,
                                                  padding: const EdgeInsets.all(6),
                                                  decoration: BoxDecoration(
                                                    color: Colors.white,
                                                    borderRadius: BorderRadius.circular(12),
                                                    border: Border.all(
                                                      color: const Color(0xFFD4AF37),
                                                      width: 2,
                                                    ),
                                                    boxShadow: [
                                                      BoxShadow(
                                                        color: Colors.black.withValues(alpha: 0.08),
                                                        blurRadius: 8,
                                                        offset: const Offset(0, 4),
                                                      ),
                                                    ],
                                                  ),
                                                  child: const Center(
                                                    child: Icon(Icons.qr_code_2, size: 84, color: Colors.black),
                                                  ),
                                                ),
                                                const SizedBox(width: 12),
                                                ClipPath(
                                                  clipper: SlantedClipper(),
                                                  child: Container(
                                                    color: Colors.black,
                                                    padding: const EdgeInsets.fromLTRB(16, 12, 36, 12),
                                                    child: const Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      mainAxisSize: MainAxisSize.min,
                                                      children: [
                                                        Text(
                                                          'SCAN UNTUK',
                                                          style: TextStyle(
                                                            color: Colors.white,
                                                            fontSize: 9,
                                                            fontWeight: FontWeight.bold,
                                                            letterSpacing: 0.5,
                                                          ),
                                                        ),
                                                        Text(
                                                          'VERIFIKASI',
                                                          style: TextStyle(
                                                            color: Color(0xFFD4AF37),
                                                            fontSize: 13,
                                                            fontWeight: FontWeight.w900,
                                                            letterSpacing: 0.5,
                                                          ),
                                                        ),
                                                        Text(
                                                          'KEANGGOTAAN',
                                                          style: TextStyle(
                                                            color: Colors.white,
                                                            fontSize: 9,
                                                            fontWeight: FontWeight.bold,
                                                            letterSpacing: 0.5,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                )
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                // 4. BOTTOM BAR (Satu Hati, Satu Dojo, Satu Prestasi)
                                Positioned(
                                  bottom: 0,
                                  left: 0,
                                  right: 0,
                                  height: 52,
                                  child: Container(
                                    color: Colors.black,
                                    padding: const EdgeInsets.symmetric(horizontal: 40),
                                    child: Row(
                                      children: [
                                        _buildBottomAccent(LucideIcons.heart, 'SATU HATI'),
                                        _buildDivider(),
                                        _buildBottomAccent(LucideIcons.award, 'SATU DOJO'),
                                        _buildDivider(),
                                        _buildBottomAccent(LucideIcons.trophy, 'SATU PRESTASI'),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 20),

                  // === BAGIAN KANAN: TOMBOL AKSI VERTIKAL ===
                  Expanded(
                    flex: 3, // Perlebar sedikit untuk Desktop
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Mengunduh kartu e-KTA ke galeri Anda...'),
                                backgroundColor: AppColors.primary,
                              ),
                            );
                          },
                          icon: const Icon(LucideIcons.download, size: 16, color: Colors.white),
                          label: const Text('Unduh E-KTA', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFD4AF37),
                            padding: const EdgeInsets.symmetric(vertical: 20), // Lebih besar
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                        const SizedBox(height: 16),
                        OutlinedButton.icon(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          icon: const Icon(LucideIcons.arrowLeft, size: 16, color: Colors.white),
                          label: const Text('Kembali', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Colors.white38),
                            padding: const EdgeInsets.symmetric(vertical: 20), // Lebih besar
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Baris Identitas
  Widget _buildMemberField(IconData icon, String title, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 5),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Color(0xFFF1E4C3), // Soft gold separator line
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, size: 14, color: Colors.black87),
          const SizedBox(width: 10),
          SizedBox(
            width: 130,
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w800,
                color: Color(0xFF555555),
                letterSpacing: 0.5,
              ),
            ),
          ),
          const Text(
            ':  ',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w900,
                color: Colors.black,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  // Aksen Bottom Bar
  Widget _buildBottomAccent(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: const Color(0xFFD4AF37)),
        const SizedBox(width: 8),
        Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.5,
          ),
        ),
      ],
    );
  }

  // Divider
  Widget _buildDivider() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 24),
      child: Text(
        '|',
        style: TextStyle(
          color: Color(0xFFD4AF37),
          fontSize: 14,
          fontWeight: FontWeight.w300,
        ),
      ),
    );
  }
}

// === Custom Clipper untuk Slanted Slits (Sudut Miring) ===
class SlantedClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height);
    path.lineTo(size.width - 20, size.height);
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

// === Custom Painter untuk background kartu miring Hitam & Emas ===
class CardBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    
    // 1. Top-Left black corner
    final tlPath = Path()
      ..moveTo(0, 0)
      ..lineTo(0, size.height * 0.26)
      ..lineTo(size.width * 0.17, 0)
      ..close();
    paint.color = Colors.black;
    canvas.drawPath(tlPath, paint);
    
    // 2. Top-Left gold border line
    final tlGoldPath = Path()
      ..moveTo(0, size.height * 0.26)
      ..lineTo(size.width * 0.17, 0)
      ..lineTo(size.width * 0.18, 0)
      ..lineTo(0, size.height * 0.275)
      ..close();
    paint.color = const Color(0xFFD4AF37); // Elegant Gold
    canvas.drawPath(tlGoldPath, paint);

    // 3. Bottom-Right black corner (trapezoid/slant)
    final brPath = Path()
      ..moveTo(size.width, size.height)
      ..lineTo(size.width, size.height * 0.45)
      ..lineTo(size.width * 0.72, size.height)
      ..close();
    paint.color = Colors.black;
    canvas.drawPath(brPath, paint);

    // 4. Bottom-Right gold border line
    final brGoldPath = Path()
      ..moveTo(size.width, size.height * 0.45)
      ..lineTo(size.width * 0.72, size.height)
      ..lineTo(size.width * 0.705, size.height)
      ..lineTo(size.width, size.height * 0.435)
      ..close();
    paint.color = const Color(0xFFD4AF37);
    canvas.drawPath(brGoldPath, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

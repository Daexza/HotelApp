// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import '../../utils/theme.dart';
// import '../auth/login_screen.dart';

// class ProfileScreen extends StatelessWidget {
//   const ProfileScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final authProvider = context.watch<AuthProvider>();

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Profil Saya'),
//         backgroundColor: AppColors.primaryBlue,
//       ),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(24),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Profile Header
//             Row(
//               children: [
//                 Container(
//                   width: 80,
//                   height: 80,
//                   decoration: BoxDecoration(
//                     color: AppColors.lightGray,
//                     shape: BoxShape.circle,
//                   ),
//                   child: const Icon(Icons.person, size: 40),
//                 ),
//                 const SizedBox(width: 16),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         authProvider.user?.name ?? 'Nama Pengguna',
//                         style: Theme.of(context).textTheme.titleLarge,
//                       ),
//                       const SizedBox(height: 4),
//                       Text(
//                         authProvider.user?.email ?? 'email@example.com',
//                         style: Theme.of(context).textTheme.bodySmall,
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 32),
//             // Settings Section
//             Text(
//               'Pengaturan',
//               style: Theme.of(context).textTheme.titleMedium,
//             ),
//             const SizedBox(height: 12),
//             ListTile(
//               contentPadding: EdgeInsets.zero,
//               title: Text('Data Pribadi', style: Theme.of(context).textTheme.bodyLarge),
//               trailing: const Icon(Icons.arrow_forward),
//               onTap: () {},
//             ),
//             ListTile(
//               contentPadding: EdgeInsets.zero,
//               title: Text('Riwayat Transaksi', style: Theme.of(context).textTheme.bodyLarge),
//               trailing: const Icon(Icons.arrow_forward),
//               onTap: () {},
//             ),
//             ListTile(
//               contentPadding: EdgeInsets.zero,
//               title: Text('Notifikasi', style: Theme.of(context).textTheme.bodyLarge),
//               trailing: const Icon(Icons.arrow_forward),
//               onTap: () {},
//             ),
//             ListTile(
//               contentPadding: EdgeInsets.zero,
//               title: Text('Tentang Aplikasi', style: Theme.of(context).textTheme.bodyLarge),
//               trailing: const Icon(Icons.arrow_forward),
//               onTap: () {},
//             ),
//             const SizedBox(height: 32),
//             // Logout Button
//             SizedBox(
//               width: double.infinity,
//               height: 56,
//               child: ElevatedButton(
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: AppColors.error,
//                 ),
//                 onPressed: () async {
//                   await authProvider.logout();
//                   if (context.mounted) {
//                     Navigator.of(context).pushAndRemoveUntil(
//                       MaterialPageRoute(builder: (context) => const LoginScreen()),
//                       (route) => false,
//                     );
//                   }
//                 },
//                 child: Text(
//                   'Keluar',
//                   style: Theme.of(context).textTheme.labelLarge?.copyWith(
//                     color: AppColors.white,
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
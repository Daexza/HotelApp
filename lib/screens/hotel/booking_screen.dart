// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import 'package:provider/provider.dart';
// import '../../models/hotel_model.dart';
// import '../../utils/theme.dart';

// class BookingScreen extends StatefulWidget {
//   final HotelModel hotel;

//   const BookingScreen({
//     super.key,
//     required this.hotel,
//   });

//   @override
//   State<BookingScreen> createState() => _BookingScreenState();
// }

// class _BookingScreenState extends State<BookingScreen> {
//   DateTime? _checkInDate;
//   DateTime? _checkOutDate;
//   int _guests = 1;
//   int _nights = 1;

//   void _selectCheckInDate() async {
//     final picked = await showDatePicker(
//       context: context,
//       initialDate: DateTime.now(),
//       firstDate: DateTime.now(),
//       lastDate: DateTime.now().add(const Duration(days: 365)),
//     );
//     if (picked != null) {
//       setState(() {
//         _checkInDate = picked;
//         if (_checkOutDate != null && _checkOutDate!.isBefore(_checkInDate!)) {
//           _checkOutDate = _checkInDate!.add(const Duration(days: 1));
//         }
//       });
//     }
//   }

//   void _selectCheckOutDate() async {
//     final picked = await showDatePicker(
//       context: context,
//       initialDate: _checkInDate?.add(const Duration(days: 1)) ?? DateTime.now().add(const Duration(days: 1)),
//       firstDate: _checkInDate?.add(const Duration(days: 1)) ?? DateTime.now().add(const Duration(days: 1)),
//       lastDate: DateTime.now().add(const Duration(days: 365)),
//     );
//     if (picked != null) {
//       setState(() {
//         _checkOutDate = picked;
//         _nights = _checkOutDate!.difference(_checkInDate!).inDays;
//       });
//     }
//   }

//   void _createBooking() async {
//     if (_checkInDate == null || _checkOutDate == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Pilih tanggal check-in dan check-out')),
//       );
//       return;
//     }

//     try {
//       final response = await context.read<HotelProvider>().getHotelDetail(widget.hotel.id);
//       // Handle booking creation
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Pemesanan berhasil dibuat')),
//       );
//       Navigator.pop(context);
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Error: $e')),
//       );
//     }
//   }

//   double getTotalPrice() {
//     final price = double.tryParse(widget.hotel.pricePerDay.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
//     return price * _nights;
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Detail Pemesanan'),
//         backgroundColor: AppColors.primaryBlue,
//       ),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(24),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Hotel Info Card
//             Container(
//               padding: const EdgeInsets.all(16),
//               decoration: BoxDecoration(
//                 color: AppColors.lightGray,
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               child: Row(
//                 children: [
//                   ClipRRect(
//                     borderRadius: BorderRadius.circular(8),
//                     child: widget.hotel.images.isNotEmpty
//                         ? Image.network(
//                       widget.hotel.images.first,
//                       width: 80,
//                       height: 80,
//                       fit: BoxFit.cover,
//                     )
//                         : Container(
//                       width: 80,
//                       height: 80,
//                       color: AppColors.mediumGray,
//                       child: const Icon(Icons.hotel),
//                     ),
//                   ),
//                   const SizedBox(width: 16),
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           widget.hotel.name,
//                           style: Theme.of(context).textTheme.titleMedium,
//                           maxLines: 1,
//                           overflow: TextOverflow.ellipsis,
//                         ),
//                         const SizedBox(height: 4),
//                         Text(
//                           widget.hotel.location,
//                           style: Theme.of(context).textTheme.bodySmall,
//                         ),
//                         const SizedBox(height: 8),
//                         Text(
//                           widget.hotel.pricePerDay,
//                           style: Theme.of(context).textTheme.titleMedium?.copyWith(
//                             color: AppColors.accentGreen,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 32),
//             // Check In Date
//             Text(
//               'Tanggal Check-In',
//               style: Theme.of(context).textTheme.titleMedium,
//             ),
//             const SizedBox(height: 8),
//             GestureDetector(
//               onTap: _selectCheckInDate,
//               child: Container(
//                 padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
//                 decoration: BoxDecoration(
//                   color: AppColors.lightGray,
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Text(
//                       _checkInDate != null
//                           ? DateFormat('d MMMM yyyy', 'id_ID').format(_checkInDate!)
//                           : 'Pilih tanggal',
//                       style: Theme.of(context).textTheme.bodyLarge,
//                     ),
//                     Icon(Icons.calendar_today, color: AppColors.primaryBlue),
//                   ],
//                 ),
//               ),
//             ),
//             const SizedBox(height: 20),
//             // Check Out Date
//             Text(
//               'Tanggal Check-Out',
//               style: Theme.of(context).textTheme.titleMedium,
//             ),
//             const SizedBox(height: 8),
//             GestureDetector(
//               onTap: _selectCheckOutDate,
//               child: Container(
//                 padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
//                 decoration: BoxDecoration(
//                   color: AppColors.lightGray,
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Text(
//                       _checkOutDate != null
//                           ? DateFormat('d MMMM yyyy', 'id_ID').format(_checkOutDate!)
//                           : 'Pilih tanggal',
//                       style: Theme.of(context).textTheme.bodyLarge,
//                     ),
//                     Icon(Icons.calendar_today, color: AppColors.primaryBlue),
//                   ],
//                 ),
//               ),
//             ),
//             const SizedBox(height: 20),
//             // Jumlah Tamu
//             Text(
//               'Jumlah Tamu',
//               style: Theme.of(context).textTheme.titleMedium,
//             ),
//             const SizedBox(height: 8),
//             Container(
//               padding: const EdgeInsets.symmetric(horizontal: 16),
//               decoration: BoxDecoration(
//                 color: AppColors.lightGray,
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   IconButton(
//                     icon: const Icon(Icons.remove),
//                     onPressed: _guests > 1 ? () => setState(() => _guests--) : null,
//                   ),
//                   Text(
//                     '$_guests orang',
//                     style: Theme.of(context).textTheme.bodyLarge,
//                   ),
//                   IconButton(
//                     icon: const Icon(Icons.add),
//                     onPressed: () => setState(() => _guests++),
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 32),
//             // Summary
//             Container(
//               padding: const EdgeInsets.all(16),
//               decoration: BoxDecoration(
//                 color: AppColors.lightGray,
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               child: Column(
//                 children: [
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Text('$_nights malam', style: Theme.of(context).textTheme.bodyMedium),
//                       Text('${widget.hotel.pricePerDay}/malam', style: Theme.of(context).textTheme.bodyMedium),
//                     ],
//                   ),
//                   const SizedBox(height: 8),
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Text('Biaya layanan', style: Theme.of(context).textTheme.bodyMedium),
//                       Text('Rp 50.000', style: Theme.of(context).textTheme.bodyMedium),
//                     ],
//                   ),
//                   const Divider(height: 20),
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Text('Total', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
//                       Text(
//                         'Rp ${getTotalPrice().toStringAsFixed(0)}',
//                         style: Theme.of(context).textTheme.titleMedium?.copyWith(
//                           color: AppColors.accentGreen,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 32),
//             // Booking Button
//             SizedBox(
//               width: double.infinity,
//               height: 56,
//               child: ElevatedButton(
//                 onPressed: _createBooking,
//                 child: Text(
//                   'Lanjutkan Pemesanan',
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
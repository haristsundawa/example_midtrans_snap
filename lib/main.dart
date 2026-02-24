import 'package:flutter/material.dart';
import 'package:sample_midtrans_snap/screen/payment/payment.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Sample Midtrans SNAP',
      routes: {PaymentScreen.routeName: (ctx) => const PaymentScreen()},
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const PaymentScreen(),
    );
  }
}

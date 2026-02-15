// import 'package:flutter/material.dart';
// import 'package:flutter_sslcommerz/model/SSLCSdkType.dart';
// import 'package:flutter_sslcommerz/model/SSLCTransactionInfoModel.dart';
// import 'package:flutter_sslcommerz/model/SSLCommerzInitialization.dart';
// import 'package:flutter_sslcommerz/model/SSLCurrencyType.dart';
// import 'package:flutter_sslcommerz/sslcommerz.dart';
// import 'package:fluttertoast/fluttertoast.dart';
//
// class SSLcommerze {
//   void initiatePayment(double amount, BuildContext context) async {
//     Sslcommerz sslcommerz = Sslcommerz(
//       initializer: SSLCommerzInitialization(
//         multi_card_name: "visa,master,bkash",
//         currency: SSLCurrencyType.BDT,
//         product_category: "Test Product",
//         sdkType: SSLCSdkType.TESTBOX,
//         store_id: "alexa64b3b55c433ae",
//         store_passwd: "alexa64b3b55c433ae@ssl",
//         total_amount: amount,
//         tran_id: DateTime.now().microsecondsSinceEpoch.toString(),
//       ),
//     );
//
//     try {
//       SSLCTransactionInfoModel result = await sslcommerz.payNow();
//       Fluttertoast.showToast(msg: result.status!);
//       if (result.status!.toLowerCase() == "failed") {
//         Fluttertoast.showToast(
//           msg: "Transaction is Failed....",
//           toastLength: Toast.LENGTH_SHORT,
//           gravity: ToastGravity.CENTER,
//           timeInSecForIosWeb: 1,
//           backgroundColor: Colors.red,
//           textColor: Colors.white,
//           fontSize: 16.0,
//         );
//       } else if (result.status!.toLowerCase() == "closed") {
//         Fluttertoast.showToast(
//           msg: "SDK Closed by User",
//           toastLength: Toast.LENGTH_SHORT,
//           gravity: ToastGravity.CENTER,
//           timeInSecForIosWeb: 1,
//           backgroundColor: Colors.red,
//           textColor: Colors.white,
//           fontSize: 16.0,
//         );
//       } else {}
//     } catch (e) {
//       debugPrint(e.toString());
//     }
//   }
// }
//
// class AddMoneyButton extends StatelessWidget {
//   final SSLcommerze sslCommerze = SSLcommerze();
//   final double amount;
//   AddMoneyButton({
//     super.key,
//     required this.amount,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       theme: ThemeData(
//         colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
//         useMaterial3: true,
//       ),
//       home: Scaffold(
//         appBar: AppBar(
//           leading: IconButton(
//             icon: const Icon(Icons.arrow_back),
//             onPressed: () {
//               Navigator.of(context).pop();
//             },
//           ),
//           backgroundColor: Colors.indigo,
//           toolbarHeight: 50.00,
//         ),
//         body: Center(
//           child: ElevatedButton(
//             onPressed: () {
//               sslCommerze.initiatePayment(
//                 amount,
//                 context,
//               );
//             },
//             child: const Text('Payment'),
//           ),
//         ),
//       ),
//     );
//   }
// }

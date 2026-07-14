import 'package:flutter/material.dart';

class ViewHouseholdsPage extends StatelessWidget {
  const ViewHouseholdsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('View Households')),
      body: Center(child: Text('Household List Content')),
    );
  }
}

import 'package:flutter/material.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_card.dart';

class WidgetsShowcaseScreen extends StatelessWidget {
  const WidgetsShowcaseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Custom Widgets'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Buttons
          const Text('Custom Buttons', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          CustomButton(
            text: 'Primary Button',
            onPressed: () {},
          ),
          const SizedBox(height: 12),
          CustomButton(
            text: 'Secondary',
            type: ButtonType.secondary,
            onPressed: () {},
          ),
          const SizedBox(height: 12),
          CustomButton(
            text: 'Outline',
            type: ButtonType.outline,
            onPressed: () {},
          ),
          const SizedBox(height: 12),
          CustomButton(
            text: 'With Icon',
            icon: Icons.send,
            onPressed: () {},
          ),
          const SizedBox(height: 12),
          const CustomButton(
            text: 'Loading',
            isLoading: true,
          ),
          
          const SizedBox(height: 32),

          // Cards
          const Text('Custom Cards', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          const CustomCard(
            child: Text('Basit Kart'),
          ),
          const SizedBox(height: 12),
          CustomCard(
            gradient: LinearGradient(
              colors: [Colors.blue, Colors.purple],
            ),
            child: const Text('Gradient Kart', style: TextStyle(color: Colors.white)),
          ),

          const SizedBox(height: 32),

          // Avatars
          const Text('Custom Avatars', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              CustomAvatar(name: 'Ahmet', size: 60),
              CustomAvatar(name: 'Ayşe', size: 60, showStatus: true, isOnline: true),
              CustomAvatar(name: 'Mehmet', size: 60, showStatus: true),
            ],
          ),

          const SizedBox(height: 32),

          // TextFields
          const Text('Custom TextFields', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          const CustomTextField(
            label: 'İsim',
            hint: 'İsminizi girin',
            prefixIcon: Icons.person,
          ),
          const SizedBox(height: 12),
          const CustomTextField(
            label: 'Email',
            hint: 'Email adresiniz',
            prefixIcon: Icons.email,
            keyboardType: TextInputType.emailAddress,
          ),

          const SizedBox(height: 32),

          // Loading
          const Text('Custom Loading', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          const CustomLoading(message: 'Yükleniyor...'),
        ],
      ),
    );
  }
}

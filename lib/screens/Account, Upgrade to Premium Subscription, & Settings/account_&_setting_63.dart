import 'package:flutter/material.dart';

class CustomHeader extends StatelessWidget {
  const CustomHeader({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
      color: Colors.grey[100],
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () {},
            child: Image.asset('assets/images/logo.png', width: 24, height: 24),
          ),
          const Text(
            'Account',
            style: TextStyle(
              fontSize: 20,
              color: Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
          GestureDetector(
            onTap: () {},
            child: Image.asset('assets/images/scan.png', width: 27, height: 23),
          ),
        ],
      ),
    );
  }
}

class SettingTile extends StatelessWidget {
  final String? iconPath; // nullable now
  final IconData? icon;
  final String title;
  final VoidCallback? onTap;
  final Color? iconColor;
  final Color? textColor;

  const SettingTile({
    Key? key,
    this.iconPath,
    required this.title,
    this.onTap,
    this.icon,
    this.iconColor,
    this.textColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.5),
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: iconPath != null
            ? Image.asset(iconPath!, width: 19, height: 22)
            : Icon(icon, color: iconColor ?? Colors.black, size: 25),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: textColor ?? Colors.black,
          ),
        ),
        trailing: const Icon(
          Icons.chevron_right,
          color: Colors.black54,
          size: 30,
        ),
        onTap: onTap,
      ),
    );
  }
}

class ProfileHeaderWidget extends StatelessWidget {
  const ProfileHeaderWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            spreadRadius: 1,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 30,
            backgroundImage: AssetImage('assets/images/profile.png'),
          ),
          const SizedBox(width: 15),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Andrew Ainsley',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'andrew.ainsley@yourdomain.com',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.black,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8.0),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(8.0),
            ),
            child: Image.asset(
              'assets/images/barcode.png',
              width: 22,
              height: 22,
            ),
          ),
        ],
      ),
    );
  }
}

class AccountScreen extends StatelessWidget {
  const AccountScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SafeArea(
        child: ListView(
          children: [
            const CustomHeader(),
            const SizedBox(height: 16),
            const ProfileHeaderWidget(),
            const SizedBox(height: 16),

            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.02),
                    spreadRadius: 1,
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Column(
                children: [
                  SettingTile(
                    iconPath: 'assets/images/location.png',
                    title: 'Manage Addresses',
                  ),
                  SettingTile(
                    iconPath: 'assets/images/payment.png',
                    title: 'Payment Methods',
                  ),
                  SettingTile(
                    iconPath: 'assets/images/security.png',
                    title: 'Account & Security',
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),


            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.02),
                    spreadRadius: 1,
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const SettingTile(
                    iconPath: 'assets/images/profilelogo.png',
                    title: 'My Profile',
                  ),
                  const SettingTile(
                    iconPath: 'assets/images/notification.png',
                    title: 'Notifications',
                  ),
                  const SettingTile(
                    iconPath: 'assets/images/linked.png',
                    title: 'Linked Accounts',
                  ),
                  const SettingTile(
                    iconPath: 'assets/images/apperance.png',
                    title: 'App Appearance',
                  ),
                  const SettingTile(
                    iconPath: 'assets/images/Data.png',
                    title: 'Data & Analytics',
                  ),
                  const SettingTile(
                    iconPath: 'assets/images/help.png',
                    title: 'Help & Support',
                  ),
                  SettingTile(
                    icon: Icons.logout,
                    title: 'Logout',
                    iconColor: Colors.red,
                    textColor: Colors.red,
                    onTap: () {
                      print("User logged out");
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 50),
          ],
        ),
      ),

      bottomNavigationBar: Container(
        color: Colors.white,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            BottomNavigationBar(
              type: BottomNavigationBarType.fixed,
              backgroundColor: Colors.white,
              selectedItemColor: Colors.black,
              unselectedItemColor: Colors.grey,
              currentIndex: 4,
              showUnselectedLabels: true,
              items: [
                BottomNavigationBarItem(
                  icon: Image.asset('assets/images/home.png', width: 22, height: 22),
                  label: 'Home',
                ),
                BottomNavigationBarItem(
                  icon: Image.asset('assets/images/heart.png', width: 22, height: 22),
                  label: 'Wishlist',
                ),
                BottomNavigationBarItem(
                  icon: Image.asset('assets/images/cart.png', width: 22, height: 22),
                  label: 'Cart',
                ),
                BottomNavigationBarItem(
                  icon: Image.asset('assets/images/order.png', width: 22, height: 22),
                  label: 'My Order',
                ),
                BottomNavigationBarItem(
                  icon: Image.asset('assets/images/pro.png', width: 22, height: 22),
                  label: 'Account',
                ),
              ],
            ),


            Container(
              color: Colors.white,
              padding: const EdgeInsets.only(top: 6, bottom: 6),
              child: Center(
                child: Image.asset(
                  'assets/images/line.png',
                  width: 120,
                  height: 5,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

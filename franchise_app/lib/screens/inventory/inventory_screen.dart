import 'package:flutter/material.dart';
import 'package:franchise_app/core/app_colors.dart';
import 'package:franchise_app/core/app_text_styles.dart';
import 'package:franchise_app/models/inventory_model.dart';
import 'package:franchise_app/screens/inventory/widgets/inventory_card.dart';
import 'package:franchise_app/widgets/common/dark_stat_card.dart';
import 'package:go_router/go_router.dart';

class InventoryScreen extends StatelessWidget {
  const InventoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Mock Data
    final List<InventoryItem> items = [
      InventoryItem(
        id: 'I-001',
        name: 'Li-Ion Cell (NMC)',
        sku: 'BAT-LIB-001',
        category: 'Battery',
        quantity: 150,
        minLevel: 50,
        price: 450.00,
        status: StockStatus.inStock,
      ),
      InventoryItem(
        id: 'I-002',
        name: 'Type-2 Charging Connector',
        sku: 'CHG-T2-005',
        category: 'Charging',
        quantity: 5,
        minLevel: 10,
        price: 3500.00,
        status: StockStatus.lowStock,
      ),
      InventoryItem(
        id: 'I-003',
        name: 'BMS Control Unit',
        sku: 'ELE-BMS-X1',
        category: 'Electronics',
        quantity: 0,
        minLevel: 2,
        price: 12000.00,
        status: StockStatus.outOfStock,
      ),
      InventoryItem(
        id: 'I-004',
        name: 'Thermal Paste (Industrial)',
        sku: 'CON-THM-50G',
        category: 'Consumables',
        quantity: 25,
        minLevel: 10,
        price: 850.00,
        status: StockStatus.inStock,
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: AppBar(
        title: Text('Inventory', style: AppTextStyles.heading2),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.black),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(
              Icons.qr_code_scanner,
              color: AppColors.primaryGreen,
            ),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          // Top Stats
          Container(
            height: 185,
            color: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: const [
                DarkStatCard(
                  title: 'Total Value',
                  value: '₹1.2L',
                  icon: Icons.currency_rupee,
                ),
                SizedBox(width: 8),
                DarkStatCard(
                  title: 'Low Stock',
                  value: '3',
                  icon: Icons.warning_amber,
                  subtext: 'ORDER NOW',
                ),
                SizedBox(width: 8),
                DarkStatCard(
                  title: 'Out of Stock',
                  value: '1',
                  icon: Icons.remove_shopping_cart,
                ),
                SizedBox(width: 8),
                DarkStatCard(
                  title: 'Categories',
                  value: '6',
                  icon: Icons.category,
                ),
              ],
            ),
          ),

          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              itemBuilder: (context, index) {
                return InventoryCard(
                  item: items[index],
                  onTap: () {
                    context.push('/inventory-details/${items[index].id}');
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // Add Item
        },
        backgroundColor: AppColors.primaryBlack,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Add Item', style: TextStyle(color: Colors.white)),
      ),
    );
  }
}

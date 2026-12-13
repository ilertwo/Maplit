import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/utils/date_format.dart';
import '../core/widgets/primary_button.dart';
import '../models/loan_item.dart';
import '../providers/loan_provider.dart';
import 'edit_item_screen.dart';
import '../core/widgets/loan_image.dart';

class ItemDetailsScreen extends StatelessWidget {
  final String itemId;

  const ItemDetailsScreen({super.key, required this.itemId});

  Future<void> _confirmDelete(BuildContext context, LoanItem item) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete item?'),
        content: Text('“${item.title}” will be removed from your list.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    context.read<LoanProvider>().delete(item.id);
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Item deleted')));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final item = context.watch<LoanProvider>().byId(itemId);
    if (item == null) return const Scaffold(); // елемент щойно видалено

    final isLent = item.type == LoanType.lent;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF8FC),
      body: Column(
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.45,
            child: Stack(
              fit: StackFit.expand,
              children: [
                LoanImage(item.imageAsset),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.7),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: MediaQuery.of(context).padding.top + 16,
                  left: 16,
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.arrow_back,
                          color: Colors.black87, size: 20),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 16,
                  left: 24,
                  child: Text(
                    item.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Text(
                    '${isLent ? 'Lent to' : 'Borrowed from'} ${item.contact}',
                    style: const TextStyle(
                        fontSize: 14, color: Color(0xFF1E1E1E)),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    updatedAgo(item.updatedAt),
                    style: const TextStyle(
                        fontSize: 12, color: Color(0xFF7A7A7A)),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Return date: ${formatDate(item.dueDate)}',
                    style: TextStyle(
                      fontSize: 12,
                      color: item.isOverdue
                          ? const Color(0xFFB3261E)
                          : const Color(0xFF7A7A7A),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Divider(color: Color(0xFFE5E0EA), height: 1),
                  const SizedBox(height: 16),
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      side: const BorderSide(color: Color(0xFFDCD6E4)),
                    ),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EditItemScreen(itemId: item.id),
                      ),
                    ),
                    child: const Text(
                      'Edit',
                      style: TextStyle(fontSize: 15, color: Color(0xFF1E1E1E)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Divider(color: Color(0xFFE5E0EA), height: 1),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: PrimaryButton(
            text: 'Delete',
            onPressed: () => _confirmDelete(context, item),
          ),
        ),
      ),
    );
  }
}
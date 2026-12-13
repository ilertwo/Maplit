import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/utils/date_format.dart';
import '../core/widgets/bottom_navigation_bar.dart';
import '../core/widgets/custom_text_field.dart';
import '../core/widgets/item_card.dart';
import '../core/widgets/section_header.dart';
import '../models/loan_item.dart';
import '../providers/auth_provider.dart';
import '../providers/loan_provider.dart';
import 'add_item_screen.dart';
import 'item_details_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final TextEditingController _search;

  @override
  void initState() {
    super.initState();
    final loans = context.read<LoanProvider>();
    _search = TextEditingController(text: loans.query)
      ..addListener(() => loans.setQuery(_search.text));
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 18) return 'Good afternoon';
    return 'Good evening';
  }

  Widget _section(String title, LoanType type, LoanProvider loans) {
    final items = loans.byType(type);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: title, count: loans.count(type).toString()),
        const SizedBox(height: 12),
        if (items.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Text('No items found',
                style: TextStyle(fontSize: 13, color: Color(0xFF7A7A7A))),
          )
        else
          SizedBox(
            height: 170,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, i) {
                final item = items[i];
                final isBorrowed = item.type == LoanType.borrowed;
                return ItemCard(
                  title: item.title,
                  subtitle: isBorrowed
                      ? 'Updated ${formatShort(item.updatedAt)}'
                      : '${item.contact} · ${formatShort(item.updatedAt)}',
                  status: item.isOverdue
                      ? 'Overdue'
                      : isBorrowed
                      ? 'Return by ${formatShort(item.dueDate)}'
                      : 'Pick up ${formatShort(item.dueDate)}',
                  statusColor: item.isOverdue
                      ? const Color(0xFFB3261E)
                      : const Color(0xFF2E7D32),
                  imageUrl: item.imageAsset,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      settings: const RouteSettings(name: 'item_details'),
                      builder: (_) => ItemDetailsScreen(itemId: item.id),
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final loans = context.watch<LoanProvider>();
    final userName = context.watch<AuthProvider>().displayName;
    final due = loans.dueSoonCount;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF8FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFAF8FC),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.menu, color: Colors.black87),
          onPressed: () {},
        ),
        title: const Text(
          'Home',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
        ),
        actions: [
          PopupMenuButton<LoanSort>(
            icon: const Icon(Icons.sort, color: Colors.black87),
            tooltip: 'Sort',
            initialValue: loans.sort,
            onSelected: loans.setSort,
            itemBuilder: (_) => const [
              PopupMenuItem(value: LoanSort.dueDate, child: Text('By return date')),
              PopupMenuItem(value: LoanSort.title, child: Text('By name')),
              PopupMenuItem(value: LoanSort.recent, child: Text('Recently updated')),
            ],
          ),
        ],
      ),
      body: loans.isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding:
        const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${_greeting()}, $userName',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E1E1E),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              due == 0
                  ? 'Nothing is due this week.'
                  : '$due ${due == 1 ? 'item needs' : 'items need'} your attention this week.',
              style: const TextStyle(
                  fontSize: 13, color: Color(0xFF7A7A7A)),
            ),
            const SizedBox(height: 20),
            CustomTextField(
              controller: _search,
              labelText: 'Search',
              hintText: 'Item or person',
              prefixIcon: const Icon(Icons.search, color: Colors.black54),
              suffixIcon: _search.text.isEmpty
                  ? null
                  : IconButton(
                icon: const Icon(Icons.cancel_outlined,
                    color: Colors.black54),
                onPressed: _search.clear,
              ),
            ),
            const SizedBox(height: 24),
            _section('I borrowed', LoanType.borrowed, loans),
            const SizedBox(height: 24),
            _section('Give this to me', LoanType.lent, loans),
            const SizedBox(height: 80),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFEFE7F8),
        elevation: 0,
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddItemScreen()),
        ),
        child: const Icon(Icons.add, color: Color(0xFF6B4FA0)),
      ),
      bottomNavigationBar: CustomBottomNavBar(
        selectedIndex: 0,
        onProfileTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ProfileScreen()),
        ),
      ),
    );
  }
}
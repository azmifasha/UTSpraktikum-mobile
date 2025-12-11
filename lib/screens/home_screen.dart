import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/amalan_provider.dart';
import '../providers/theme_provider.dart';
import 'add_amalan_screen.dart';
import 'hadis_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  IconData _getIconForCategory(String category) {
    switch (category.toLowerCase()) {
      case 'shalat wajib':
        return Icons.mosque_outlined;
      case 'shalat sunnah':
        return Icons.nightlight_round;
      case 'dzikir':
        return Icons.auto_stories_outlined;
      case 'al-quran':
        return Icons.menu_book_outlined;
      case 'sedekah':
        return Icons.volunteer_activism_outlined;
      default:
        return Icons.check_circle_outline;
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Provider.of<AmalanProvider>(context, listen: false)
            .loadAmalanHariIni()
            .catchError((error) {
          debugPrint('Error loading amalan: $error');
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Amal Checklist'),
          actions: [
            IconButton(
              icon: const Icon(Icons.book_outlined),
              tooltip: 'Hadis Harian',
              onPressed: () async {
                await Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const HadisScreen(),
                  ),
                );
                if (mounted) {
                  // Refresh after returning from hadis screen
                  setState(() {});
                }
              },
            ),
            IconButton(
              icon: Icon(
                Provider.of<ThemeProvider>(context).isDarkMode
                    ? Icons.light_mode
                    : Icons.dark_mode,
              ),
              onPressed: () {
                Provider.of<ThemeProvider>(context, listen: false)
                    .toggleTheme();
              },
            ),
            IconButton(
              icon: const Icon(Icons.cloud_download),
              tooltip: 'Isi contoh data',
              onPressed: () async {
                // Don't keep a BuildContext-acquired object across the await.
                final providerBefore =
                    Provider.of<AmalanProvider>(context, listen: false);
                await providerBefore.seedDefaultAmalan();
                if (!mounted) return;
                final provider =
                    Provider.of<AmalanProvider>(context, listen: false);
                final message = provider.amalanList.isNotEmpty
                    ? 'Contoh data ditambahkan/tersedia.'
                    : 'Gagal menambahkan contoh data.';
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(message)),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.person),
              tooltip: 'Profile',
              onPressed: () async {
                await Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const ProfileScreen(),
                  ),
                );
                if (mounted) {
                  // Refresh after returning from profile screen
                  setState(() {});
                }
              },
            ),
          ],
        ),
        body: Consumer<AmalanProvider>(
          builder: (context, amalanProvider, child) {
            final amalanList = amalanProvider.amalanList;
            final progress = amalanProvider.getProgress();

            return Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16.0),
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor.withOpacity(0.1),
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(24),
                      bottomRight: Radius.circular(24),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Greeting + today's day/date
                      Builder(builder: (context) {
                        final now = DateTime.now();
                        final dayName =
                            DateFormat.EEEE().format(now); // e.g., Monday
                        final dateStr = DateFormat.yMMMMd()
                            .format(now); // e.g., October 29, 2025
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Selamat menjalankan ibadah',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '$dayName, $dateStr',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: Colors.grey[700],
                                  ),
                            ),
                            const SizedBox(height: 12),
                          ],
                        );
                      }),
                      // Weekly summary strip
                      Consumer<AmalanProvider>(builder: (context, provider, _) {
                        final weekly = provider.weeklySummary;
                        if (weekly.isEmpty) {
                          return const SizedBox.shrink();
                        }
                        final dayOrder = [
                          'Mon',
                          'Tue',
                          'Wed',
                          'Thu',
                          'Fri',
                          'Sat',
                          'Sun'
                        ];
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Ringkasan Mingguan',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              height: 84,
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: dayOrder.map((d) {
                                  final dayData =
                                      weekly[d] ?? {'completed': 0, 'total': 0};
                                  final total = dayData['total'] ?? 0;
                                  final completed = dayData['completed'] ?? 0;
                                  final percent =
                                      total == 0 ? 0.0 : (completed / total);
                                  return Expanded(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        // vertical bar
                                        SizedBox(
                                          height: 48,
                                          width: 18,
                                          child: Stack(
                                            alignment: Alignment.bottomCenter,
                                            children: [
                                              Container(
                                                decoration: BoxDecoration(
                                                  color: Colors.grey[300],
                                                  borderRadius:
                                                      BorderRadius.circular(6),
                                                ),
                                                width: 18,
                                                height: 48,
                                              ),
                                              FractionallySizedBox(
                                                heightFactor:
                                                    percent.clamp(0.0, 1.0),
                                                child: Container(
                                                  width: 18,
                                                  decoration: BoxDecoration(
                                                    color: Theme.of(context)
                                                        .primaryColor,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            6),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          d,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall,
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                        );
                      }),
                      // Divider between weekly and today progress
                      const SizedBox(height: 8),
                      Divider(color: Colors.grey[300]),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Progress Hari Ini',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          Text(
                            '${(progress * 100).toInt()}%',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context).primaryColor,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 8,
                          backgroundColor: Colors.grey[300],
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Theme.of(context).primaryColor,
                          ),
                        ),
                      ),
                      if (progress == 1.0) ...[
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.green.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.celebration,
                                color: Theme.of(context).primaryColor,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Alhamdulillah, semua amalan selesai!',
                                style: TextStyle(
                                  color: Theme.of(context).primaryColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    key: const ValueKey('amalan_list'),
                    padding: const EdgeInsets.only(top: 8),
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: amalanList.length,
                    itemBuilder: (context, index) {
                      final amalan = amalanList[index];
                      return RepaintBoundary(
                        key: ValueKey(amalan.id),
                        child: Card(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 16.0,
                            vertical: 8.0,
                          ),
                          child: ListTile(
                            leading: Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: amalan.isCompleted
                                    ? Colors.green.withOpacity(0.1)
                                    : Colors.transparent,
                              ),
                              child: IconButton(
                                icon: Icon(
                                  amalan.isCompleted
                                      ? Icons.check_circle
                                      : Icons.radio_button_unchecked,
                                  color: amalan.isCompleted
                                      ? Colors.green
                                      : Colors.grey,
                                ),
                                onPressed: () {
                                  amalanProvider.toggleAmalan(amalan);
                                },
                              ),
                            ),
                            title: Text(
                              amalan.nama,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                decoration: amalan.isCompleted
                                    ? TextDecoration.lineThrough
                                    : null,
                                color: amalan.isCompleted
                                    ? Colors.grey
                                    : Theme.of(context)
                                        .textTheme
                                        .bodyLarge
                                        ?.color,
                              ),
                            ),
                            subtitle: Row(
                              children: [
                                Icon(
                                  _getIconForCategory(amalan.kategori),
                                  size: 16,
                                  color: Colors.grey[600],
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  amalan.kategori,
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                            trailing: IconButton(
                              icon: Icon(
                                Icons.delete_outline,
                                color: Theme.of(context).colorScheme.error,
                              ),
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    title: const Text('Hapus Amalan'),
                                    content: Text(
                                      'Apakah Anda yakin ingin menghapus "${amalan.nama}"?',
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () {
                                          Navigator.pop(context);
                                        },
                                        child: const Text('BATAL'),
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          Navigator.pop(context);
                                          amalanProvider
                                              .deleteAmalan(amalan.id!);
                                        },
                                        child: const Text('HAPUS'),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () async {
            try {
              await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const AddAmalanScreen(),
                ),
              );
              if (mounted) {
                // Refresh amalan list after adding new amalan
                await Provider.of<AmalanProvider>(context, listen: false)
                    .loadAmalanHariIni();
              }
            } catch (e) {
              debugPrint('Error navigating to add amalan: $e');
            }
          },
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}

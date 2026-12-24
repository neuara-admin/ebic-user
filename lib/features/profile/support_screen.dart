import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/api/api_client.dart';
import '../../core/api/api_endpoints.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/widgets/ebic_card.dart';
import '../../shared/widgets/ebic_button.dart';
import '../../shared/widgets/status_badge.dart';
import '../../core/theme/app_theme.dart';

class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key});

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> with SingleTickerProviderStateMixin {
  final ApiClient _api = ApiClient();
  late TabController _tabController;

  List<Map<String, dynamic>> _tickets = [];
  List<Map<String, dynamic>> _articles = [];
  bool _isLoadingArticles = false;
  String _faqSearch = '';
  String _selectedFaqCategory = 'ALL';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _fetchTickets();
    _fetchArticles();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _fetchArticles() async {
    setState(() => _isLoadingArticles = true);
    try {
      final res = await _api.get<dynamic>(ApiEndpoints.supportArticles);
      if (res.success && res.data != null) {
        final raw = res.data;
        List<dynamic> list = [];
        if (raw is List) {
          list = raw;
        } else if (raw is Map && raw['items'] is List) {
          list = raw['items'];
        }
        if (list.isNotEmpty && mounted) {
          setState(() {
            _articles = list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
            _isLoadingArticles = false;
          });
          return;
        }
      }
    } catch (_) {}

    if (mounted) {
      setState(() {
        _articles = [];
        _isLoadingArticles = false;
      });
    }
  }

  Future<void> _fetchTickets() async {
    try {
      final res = await _api.get<dynamic>(ApiEndpoints.supportTickets);
      if (res.success && res.data != null) {
        final raw = res.data;
        List<dynamic> list = [];
        if (raw is List) {
          list = raw;
        } else if (raw is Map && raw['items'] is List) {
          list = raw['items'];
        } else if (raw is Map && raw['tickets'] is List) {
          list = raw['tickets'];
        }
        if (mounted) {
          setState(() {
            _tickets = list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
          });
          return;
        }
      }
    } catch (_) {}
  }

  void _openTicketChat(Map<String, dynamic> ticket) {
    final ticketId = ticket['id']?.toString() ?? '';
    final ticketNumber = ticket['ticketNumber'] ?? 'Ticket';
    final status = (ticket['status'] ?? 'OPEN').toString().toUpperCase();
    final msgCtrl = TextEditingController();
    final scrollCtrl = ScrollController();
    List<dynamic> messages = (ticket['messages'] as List<dynamic>?) ?? [];
    bool isSending = false;
    bool isLoadingMessages = messages.isEmpty;
    bool isTicketClosed = status == 'CLOSED' || status == 'CANCELLED';
    bool hasRequestedFetch = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          if (!hasRequestedFetch && ticketId.isNotEmpty) {
            hasRequestedFetch = true;
            _api.get<dynamic>(ApiEndpoints.supportTicketMessages(ticketId)).then((res) {
              if (ctx.mounted && res.success && res.data != null) {
                final raw = res.data;
                List<dynamic> loaded = [];
                if (raw is List) {
                  loaded = raw;
                } else if (raw is Map && raw['messages'] is List) {
                  loaded = raw['messages'];
                }
                setModalState(() {
                  messages = loaded;
                  isLoadingMessages = false;
                });
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (scrollCtrl.hasClients) {
                    scrollCtrl.jumpTo(scrollCtrl.position.maxScrollExtent);
                  }
                });
              } else if (ctx.mounted) {
                setModalState(() {
                  isLoadingMessages = false;
                });
              }
            }).catchError((_) {
              if (ctx.mounted) {
                setModalState(() {
                  isLoadingMessages = false;
                });
              }
            });
          }

          final isDark = context.isDark;

          return Material(
            color: Colors.transparent,
            child: Container(
              height: MediaQuery.of(ctx).size.height * 0.85,
              padding: EdgeInsets.only(
                top: 14,
                left: 16,
                right: 16,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
              ),
              decoration: BoxDecoration(
                color: isDark ? AppColors.slate900 : Colors.white,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                children: [
                  // Handle bar
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.slate700 : AppColors.slate300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),

                  // Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '#$ticketNumber',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: isDark ? Colors.white : AppColors.slate900,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              ticket['subject'] ?? '',
                              style: TextStyle(fontSize: 12, color: isDark ? AppColors.slate400 : AppColors.slate600),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Row(
                        children: [
                          StatusBadge(status: status),
                          IconButton(
                            icon: Icon(Icons.close, color: isDark ? Colors.white : AppColors.slate700),
                            onPressed: () => Navigator.pop(ctx),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const Divider(height: 16),

                  // Messages list
                  Expanded(
                    child: isLoadingMessages
                        ? const Center(child: CircularProgressIndicator())
                        : messages.isEmpty
                            ? Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(24),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.chat_bubble_outline_rounded, size: 40, color: AppColors.slate300),
                                      const SizedBox(height: 10),
                                      Text(
                                        ticket['description'] ?? 'No messages yet.',
                                        style: const TextStyle(color: AppColors.slate600, fontSize: 13),
                                        textAlign: TextAlign.center,
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            : ListView.builder(
                                controller: scrollCtrl,
                                itemCount: messages.length,
                                itemBuilder: (ctx, i) {
                                  final m = messages[i];
                                  final senderType = (m['senderType'] ?? 'CUSTOMER').toString().toUpperCase();
                                  final isMe = senderType == 'CUSTOMER';
                                  return Align(
                                    alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                                    child: Container(
                                      margin: const EdgeInsets.symmetric(vertical: 4),
                                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                      constraints: BoxConstraints(maxWidth: MediaQuery.of(ctx).size.width * 0.75),
                                      decoration: BoxDecoration(
                                        color: isMe ? AppColors.primary : (isDark ? AppColors.slate800 : AppColors.slate100),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Column(
                                        crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            isMe ? 'You' : 'EBIC Support',
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                              color: isMe ? Colors.white70 : (isDark ? AppColors.slate400 : AppColors.slate500),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            (m['message'] ?? '').toString(),
                                            style: TextStyle(
                                              fontSize: 13,
                                              color: isMe ? Colors.white : (isDark ? Colors.white : AppColors.slate900),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                  ),

                  // Bottom input or closed alert
                  if (isTicketClosed)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.slate800 : AppColors.slate100,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.lock_outline, size: 18, color: AppColors.slate500),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'This ticket is closed.',
                              style: TextStyle(fontSize: 12, color: isDark ? AppColors.slate400 : AppColors.slate600),
                            ),
                          ),
                          TextButton(
                            onPressed: () async {
                              try {
                                await _api.post(ApiEndpoints.supportTicketReopen(ticketId), body: {'reason': 'Customer requested reopen'});
                                Navigator.pop(ctx);
                                _fetchTickets();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Ticket reopened')),
                                );
                              } catch (err) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Could not reopen: $err')),
                                );
                              }
                            },
                            child: const Text('Reopen'),
                          ),
                        ],
                      ),
                    )
                  else
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: msgCtrl,
                            style: TextStyle(color: isDark ? Colors.white : AppColors.slate900),
                            decoration: InputDecoration(
                              hintText: 'Type your message...',
                              hintStyle: TextStyle(color: isDark ? AppColors.slate500 : AppColors.slate400),
                              filled: true,
                              fillColor: isDark ? AppColors.slate800 : Colors.white,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(24),
                                borderSide: BorderSide(color: isDark ? AppColors.slate700 : AppColors.slate200),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(24),
                                borderSide: BorderSide(color: isDark ? AppColors.slate700 : AppColors.slate200),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          icon: isSending
                              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                              : const Icon(Icons.send_rounded, color: AppColors.primary),
                          onPressed: isSending
                              ? null
                              : () async {
                                  final text = msgCtrl.text.trim();
                                  if (text.isEmpty) return;
                                  setModalState(() => isSending = true);
                                  try {
                                    await _api.post(
                                      ApiEndpoints.supportTicketMessages(ticketId),
                                      body: {'message': text},
                                    );
                                    msgCtrl.clear();
                                    setModalState(() {
                                      messages.add({
                                        'senderType': 'CUSTOMER',
                                        'message': text,
                                        'createdAt': DateTime.now().toIso8601String(),
                                      });
                                      isSending = false;
                                    });
                                    _fetchTickets();
                                    WidgetsBinding.instance.addPostFrameCallback((_) {
                                      if (scrollCtrl.hasClients) {
                                        scrollCtrl.animateTo(
                                          scrollCtrl.position.maxScrollExtent,
                                          duration: const Duration(milliseconds: 250),
                                          curve: Curves.easeOut,
                                        );
                                      }
                                    });
                                  } catch (e) {
                                    setModalState(() => isSending = false);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text('Failed to send: $e')),
                                    );
                                  }
                                },
                        ),
                      ],
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final filteredFaqs = _articles.where((a) {
      final matchesSearch = _faqSearch.isEmpty ||
          (a['title'] ?? '').toString().toLowerCase().contains(_faqSearch.toLowerCase()) ||
          (a['content'] ?? '').toString().toLowerCase().contains(_faqSearch.toLowerCase());
      final matchesCat = _selectedFaqCategory == 'ALL' ||
          (a['category'] ?? '').toString().toUpperCase() == _selectedFaqCategory;
      return matchesSearch && matchesCat;
    }).toList();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Help & Support'),
        bottom: TabBar(
          controller: _tabController,
          labelColor: isDark ? AppColors.primaryLight : AppColors.primaryDark,
          unselectedLabelColor: isDark ? AppColors.slate400 : AppColors.slate500,
          indicatorColor: AppColors.primary,
          tabs: const [
            Tab(text: 'FAQs & Guides'),
            Tab(text: 'Call & Chat'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // FAQs Tab
          RefreshIndicator(
            onRefresh: _fetchArticles,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Concierge banner
                EbicCard(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.primarySubtle,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.headset_mic_rounded, color: AppColors.primary, size: 28),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '24/7 Concierge Support',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: isDark ? Colors.white : AppColors.slate900,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Dedicated customer support across orders, diet plans & health pass.',
                              style: TextStyle(color: isDark ? AppColors.slate400 : AppColors.slate500, fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Section 61: Search Input
                TextField(
                  onChanged: (v) => setState(() => _faqSearch = v.trim()),
                  style: TextStyle(color: isDark ? Colors.white : AppColors.slate900),
                  decoration: InputDecoration(
                    hintText: 'Search help topics...',
                    hintStyle: TextStyle(color: isDark ? AppColors.slate400 : AppColors.slate500),
                    prefixIcon: Icon(Icons.search, color: isDark ? AppColors.slate400 : AppColors.slate400),
                    filled: true,
                    fillColor: isDark ? AppColors.slate900 : Colors.white,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: isDark ? AppColors.slate700 : AppColors.slate200),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: isDark ? AppColors.slate700 : AppColors.slate200),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Category chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      ChoiceChip(
                        label: const Text('All'),
                        selected: _selectedFaqCategory == 'ALL',
                        onSelected: (val) {
                          if (val) setState(() => _selectedFaqCategory = 'ALL');
                        },
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: const Text('Chef Booking'),
                        selected: _selectedFaqCategory == 'BOOKING' || _selectedFaqCategory == 'CHEF',
                        onSelected: (val) {
                          if (val) setState(() => _selectedFaqCategory = 'BOOKING');
                        },
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: const Text('Health Pass'),
                        selected: _selectedFaqCategory == 'HEALTH_PASS',
                        onSelected: (val) {
                          if (val) setState(() => _selectedFaqCategory = 'HEALTH_PASS');
                        },
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: const Text('Refunds'),
                        selected: _selectedFaqCategory == 'REFUND',
                        onSelected: (val) {
                          if (val) setState(() => _selectedFaqCategory = 'REFUND');
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                Text(
                  'Frequently Asked Questions',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: isDark ? Colors.white : AppColors.slate900,
                  ),
                ),
                const SizedBox(height: 12),

                if (_isLoadingArticles)
                  const Center(child: CircularProgressIndicator())
                else if (filteredFaqs.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Text('No articles found matching "$_faqSearch"', style: TextStyle(color: isDark ? AppColors.slate400 : AppColors.slate500)),
                    ),
                  )
                else
                  ...filteredFaqs.map((f) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: EbicCard(
                          child: ExpansionTile(
                            tilePadding: EdgeInsets.zero,
                            childrenPadding: const EdgeInsets.only(top: 8, bottom: 4),
                            iconColor: isDark ? AppColors.slate300 : AppColors.slate700,
                            collapsedIconColor: isDark ? AppColors.slate400 : AppColors.slate500,
                            title: Text(
                              (f['title'] ?? '').toString(),
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: isDark ? Colors.white : AppColors.slate900),
                            ),
                            children: [
                              Text(
                                (f['content'] ?? '').toString(),
                                style: TextStyle(fontSize: 12, color: isDark ? AppColors.slate300 : AppColors.slate600, height: 1.4),
                              ),
                            ],
                          ),
                        ),
                      )),
              ],
            ),
          ),

          // Call & Chat Support Tab (ticket-creation flow removed)
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              EbicCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.primarySubtle,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.call_rounded, color: AppColors.primary, size: 22),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Call Customer Support',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Speak directly with our support team (8 AM – 10 PM)',
                                style: TextStyle(fontSize: 12, color: AppColors.slate500),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    EbicButton(
                      label: 'Call Support',
                      icon: Icons.phone_in_talk_rounded,
                      onPressed: () async {
                        final uri = Uri(scheme: 'tel', path: '+918000000000');
                        if (await canLaunchUrl(uri)) {
                          await launchUrl(uri);
                        } else if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Unable to open phone dialer.')),
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              EbicCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.primarySubtle,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.chat_bubble_rounded, color: AppColors.primary, size: 22),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Live Chat Support',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Chat with our support team if you need quick help',
                                style: TextStyle(fontSize: 12, color: AppColors.slate500),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    EbicButton(
                      label: 'Start Live Chat',
                      icon: Icons.forum_outlined,
                      onPressed: () {
                        if (_tickets.isNotEmpty) {
                          _openTicketChat(_tickets.first);
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Connecting to live support chat...')),
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

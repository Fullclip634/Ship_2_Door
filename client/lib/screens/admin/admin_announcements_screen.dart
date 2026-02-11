import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/constants.dart';
import '../../services/api_service.dart';
import '../../utils/helpers.dart';
import '../../widgets/common_widgets.dart';

class AdminAnnouncementsScreen extends StatefulWidget {
  const AdminAnnouncementsScreen({super.key});

  @override
  State<AdminAnnouncementsScreen> createState() =>
      _AdminAnnouncementsScreenState();
}

class _AdminAnnouncementsScreenState extends State<AdminAnnouncementsScreen> {
  final ApiService _api = ApiService();
  List<dynamic> _announcements = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAnnouncements();
  }

  Future<void> _loadAnnouncements() async {
    setState(() => _isLoading = true);
    try {
      final response = await _api.getAnnouncements();
      setState(() {
        _announcements = response.data['announcements'] ?? [];
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _showCreateDialog({Map<String, dynamic>? existing}) {
    final titleCtrl = TextEditingController(text: existing?['title'] ?? '');
    final messageCtrl = TextEditingController(text: existing?['message'] ?? '');
    String priority = existing?['priority'] ?? 'normal';
    final isEditing = existing != null;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  isEditing ? 'Edit Announcement' : 'New Announcement',
                  style: GoogleFonts.inter(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(
                    hintText: 'Title',
                    prefixIcon: Icon(Icons.title_rounded, size: 20),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: messageCtrl,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    hintText: 'Message',
                    prefixIcon: Padding(
                      padding: EdgeInsets.only(bottom: 72),
                      child: Icon(Icons.message_rounded, size: 20),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Priority',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: ['low', 'normal', 'high', 'urgent'].map((p) {
                    final isSelected = priority == p;
                    Color color;
                    switch (p) {
                      case 'low':
                        color = AppColors.textLight;
                        break;
                      case 'normal':
                        color = AppColors.info;
                        break;
                      case 'high':
                        color = AppColors.warning;
                        break;
                      case 'urgent':
                        color = AppColors.error;
                        break;
                      default:
                        color = AppColors.info;
                    }
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => setSheetState(() => priority = p),
                        child: Container(
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? color.withValues(alpha: 0.12)
                                : AppColors.surfaceVariant,
                            borderRadius: BorderRadius.circular(10),
                            border: isSelected
                                ? Border.all(color: color, width: 1.5)
                                : null,
                          ),
                          child: Center(
                            child: Text(
                              p[0].toUpperCase() + p.substring(1),
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: isSelected
                                    ? color
                                    : AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      if (titleCtrl.text.isEmpty || messageCtrl.text.isEmpty) {
                        Helpers.showSnackBar(
                          ctx,
                          'Title and message required',
                          isError: true,
                        );
                        return;
                      }
                      try {
                        if (isEditing) {
                          await _api.updateAnnouncement(existing!['id'], {
                            'title': titleCtrl.text.trim(),
                            'message': messageCtrl.text.trim(),
                            'priority': priority,
                          });
                        } else {
                          await _api.createAnnouncement({
                            'title': titleCtrl.text.trim(),
                            'message': messageCtrl.text.trim(),
                            'priority': priority,
                          });
                        }
                        if (ctx.mounted) Navigator.pop(ctx);
                        Helpers.showSnackBar(
                          context,
                          isEditing ? 'Updated!' : 'Announcement posted!',
                        );
                        _loadAnnouncements();
                      } catch (e) {
                        if (ctx.mounted) {
                          Helpers.showSnackBar(ctx, 'Failed', isError: true);
                        }
                      }
                    },
                    icon: Icon(
                      isEditing ? Icons.save_rounded : Icons.campaign_rounded,
                      size: 20,
                    ),
                    label: Text(
                      isEditing ? 'Save Changes' : 'Post Announcement',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Announcements',
          style: GoogleFonts.inter(fontWeight: FontWeight.w800),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateDialog(),
        icon: const Icon(Icons.add_rounded),
        label: Text(
          'Post',
          style: GoogleFonts.inter(fontWeight: FontWeight.w600),
        ),
      ),
      body: _isLoading
          ? const LoadingWidget()
          : _announcements.isEmpty
          ? const EmptyState(
              icon: Icons.campaign_outlined,
              title: 'No announcements',
              subtitle: 'Post your first announcement',
            )
          : RefreshIndicator(
              onRefresh: _loadAnnouncements,
              color: AppColors.primary,
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
                itemCount: _announcements.length,
                itemBuilder: (context, index) {
                  final a = _announcements[index];
                  Color priorityColor;
                  switch (a['priority']) {
                    case 'high':
                      priorityColor = AppColors.warning;
                      break;
                    case 'urgent':
                      priorityColor = AppColors.error;
                      break;
                    default:
                      priorityColor = AppColors.info;
                  }

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.border.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: priorityColor.withValues(
                                        alpha: 0.12,
                                      ),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(
                                      Icons.campaign_rounded,
                                      color: priorityColor,
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          a['title'] ?? '',
                                          style: GoogleFonts.inter(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Row(
                                          children: [
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 6,
                                                    vertical: 2,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: priorityColor.withValues(
                                                  alpha: 0.12,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                              ),
                                              child: Text(
                                                (a['priority'] ?? 'normal')
                                                    .toUpperCase(),
                                                style: GoogleFonts.inter(
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w700,
                                                  color: priorityColor,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              Helpers.timeAgo(a['created_at']),
                                              style: GoogleFonts.inter(
                                                fontSize: 12,
                                                color: AppColors.textLight,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  PopupMenuButton<String>(
                                    onSelected: (v) async {
                                      if (v == 'edit') {
                                        _showCreateDialog(existing: a);
                                      } else if (v == 'delete') {
                                        try {
                                          await _api.deleteAnnouncement(
                                            a['id'],
                                          );
                                          Helpers.showSnackBar(
                                            context,
                                            'Deleted',
                                          );
                                          _loadAnnouncements();
                                        } catch (e) {
                                          Helpers.showSnackBar(
                                            context,
                                            'Failed',
                                            isError: true,
                                          );
                                        }
                                      }
                                    },
                                    itemBuilder: (_) => [
                                      const PopupMenuItem(
                                        value: 'edit',
                                        child: Row(
                                          children: [
                                            Icon(Icons.edit_rounded, size: 18),
                                            SizedBox(width: 8),
                                            Text('Edit'),
                                          ],
                                        ),
                                      ),
                                      const PopupMenuItem(
                                        value: 'delete',
                                        child: Row(
                                          children: [
                                            Icon(
                                              Icons.delete_rounded,
                                              size: 18,
                                              color: AppColors.error,
                                            ),
                                            SizedBox(width: 8),
                                            Text(
                                              'Delete',
                                              style: TextStyle(
                                                color: AppColors.error,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                a['message'] ?? '',
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  color: AppColors.textSecondary,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
    );
  }
}

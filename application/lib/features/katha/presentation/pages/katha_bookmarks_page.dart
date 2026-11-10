import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/localization/bloc/locale_bloc.dart';
import '../../../../core/router/app_router.dart';
import '../bloc/bookmark/katha_bookmark_bloc.dart';
import '../bloc/bookmark/katha_bookmark_event.dart';
import '../bloc/bookmark/katha_bookmark_state.dart';
import '../widgets/katha_app_bar.dart';

class KathaBookmarksPage extends StatefulWidget {
  const KathaBookmarksPage({super.key});

  @override
  State<KathaBookmarksPage> createState() => _KathaBookmarksPageState();
}

class _KathaBookmarksPageState extends State<KathaBookmarksPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    context.read<KathaBookmarkBloc>().add(const LoadKathaBookmarksEvent());
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _handleBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.katha);
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeLanguage = context.watch<LocaleBloc>().state.locale.languageCode;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _handleBack(context);
      },
      child: Scaffold(
        backgroundColor: AppColors.pearlSurface,
        appBar: KathaAppBar(
          title: activeLanguage == 'gu' ? 'મારા બુકમાર્ક્સ' : 'Saved Bookmarks',
          subtitle: 'સાચવેલી કથાઓ અને પ્રસંગો',
          onBack: () => _handleBack(context),
        ),
        body: Column(
          children: [
            Container(
              color: AppColors.pearlSurface,
              child: TabBar(
                controller: _tabController,
                indicatorColor: AppColors.saffron,
                labelColor: AppColors.saffron,
                unselectedLabelColor: AppColors.textMuted,
                labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                tabs: [
                  Tab(text: activeLanguage == 'gu' ? 'કથાઓ (Stories)' : 'Stories'),
                  Tab(text: activeLanguage == 'gu' ? 'પ્રસંગો (Segments)' : 'Segments'),
                ],
              ),
            ),
            Expanded(
              child: BlocBuilder<KathaBookmarkBloc, KathaBookmarkState>(
                builder: (context, state) {
                  if (state is KathaBookmarkLoading || state is KathaBookmarkInitial) {
                    return const Center(child: CircularProgressIndicator(color: AppColors.saffron));
                  }

                  if (state is KathaBookmarkLoaded) {
                    return TabBarView(
                      controller: _tabController,
                      children: [
                        // Story Bookmarks
                        state.storyBookmarks.isEmpty
                            ? _buildEmptyState(
                                activeLanguage == 'gu'
                                    ? 'હજી સુધી કોઈ કથા બુકમાર્ક કરેલ નથી.'
                                    : 'No stories bookmarked yet.',
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.all(16),
                                itemCount: state.storyBookmarks.length,
                                itemBuilder: (context, index) {
                                  final bm = state.storyBookmarks[index];
                                  return Card(
                                    color: AppColors.cardSurface,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                      side: const BorderSide(color: AppColors.border),
                                    ),
                                    child: ListTile(
                                      title: Text(bm.storyTitle, style: AppTypography.cardTitle),
                                      trailing: IconButton(
                                        icon: const Icon(Icons.delete_outline, color: AppColors.destructive, size: 20),
                                        onPressed: () {
                                          context.read<KathaBookmarkBloc>().add(
                                                RemoveKathaBookmarkEvent(bm.id),
                                              );
                                        },
                                      ),
                                      onTap: () => context.push('/katha/story/${bm.storyId}'),
                                    ),
                                  );
                                },
                              ),

                        // Segment Bookmarks
                        state.segmentBookmarks.isEmpty
                            ? _buildEmptyState(
                                activeLanguage == 'gu'
                                    ? 'હજી સુધી કોઈ પ્રસંગ બુકમાર્ક કરેલ નથી.'
                                    : 'No segments bookmarked yet.',
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.all(16),
                                itemCount: state.segmentBookmarks.length,
                                itemBuilder: (context, index) {
                                  final bm = state.segmentBookmarks[index];
                                  return Card(
                                    color: AppColors.cardSurface,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                      side: const BorderSide(color: AppColors.border),
                                    ),
                                    child: ListTile(
                                      title: Text(
                                        bm.segmentTitle ?? bm.storyTitle,
                                        style: AppTypography.cardTitle.copyWith(fontSize: 14),
                                      ),
                                      subtitle: Text(bm.storyTitle, style: AppTypography.cardSubtitle),
                                      trailing: IconButton(
                                        icon: const Icon(Icons.delete_outline, color: AppColors.destructive, size: 20),
                                        onPressed: () {
                                          context.read<KathaBookmarkBloc>().add(
                                                RemoveKathaBookmarkEvent(bm.id),
                                              );
                                        },
                                      ),
                                      onTap: () => context.push('/katha/story/${bm.storyId}/read'),
                                    ),
                                  );
                                },
                              ),
                      ],
                    );
                  }

                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.bookmark_border, size: 48, color: AppColors.textMuted),
          const SizedBox(height: 12),
          Text(message, style: AppTypography.cardSubtitle),
        ],
      ),
    );
  }
}

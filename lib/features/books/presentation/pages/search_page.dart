import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';

import '../../../../core/localization/l10n/app_localizations.dart';
import '../../../../core/widgets/empty_view.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/offline_banner.dart';
import '../../domain/entities/book.dart';
import '../../domain/usecases/search_books.dart';
import '../cubit/search_cubit.dart';
import '../cubit/search_state.dart';
import '../widgets/book_list_item.dart';
import '../widgets/language_button.dart';
import 'book_details_page.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  /// Typing is debounced so a search is sent once the user pauses, not on
  /// every keystroke.
  static const Duration _debounceDuration = Duration(milliseconds: 450);

  /// How close to the bottom the list must be before the next page is asked for.
  static const double _loadMoreThreshold = 320;

  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_handleScroll);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scrollController
      ..removeListener(_handleScroll)
      ..dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _handleScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - _loadMoreThreshold) {
      context.read<SearchCubit>().loadMore();
    }
  }

  void _handleQueryChanged(String value) {
    _debounce?.cancel();
    final query = value.trim();
    if (query.length < SearchBooks.minQueryLength) {
      context.read<SearchCubit>().clear();
      return;
    }
    _debounce = Timer(_debounceDuration, () {
      if (!mounted) return;
      context.read<SearchCubit>().search(query);
    });
  }

  void _handleSubmitted(String value) {
    _debounce?.cancel();
    final query = value.trim();
    if (query.length < SearchBooks.minQueryLength) return;
    FocusScope.of(context).unfocus();
    context.read<SearchCubit>().search(query);
  }

  void _clearSearch() {
    _debounce?.cancel();
    _searchController.clear();
    FocusScope.of(context).unfocus();
    context.read<SearchCubit>().clear();
  }

  void _openBook(Book book) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => BookDetailsPage(book: book),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: const <Widget>[LanguageButton(), SizedBox(width: 4)],
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: TextField(
                controller: _searchController,
                onChanged: _handleQueryChanged,
                onSubmitted: _handleSubmitted,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: l10n.searchHint,
                  prefixIcon: const Icon(Icons.search),
                  border: const OutlineInputBorder(),
                  suffixIcon: ValueListenableBuilder<TextEditingValue>(
                    valueListenable: _searchController,
                    builder: (context, value, child) {
                      if (value.text.isEmpty) return const SizedBox.shrink();
                      return IconButton(
                        tooltip: l10n.clearSearch,
                        icon: const Icon(Icons.close),
                        onPressed: _clearSearch,
                      );
                    },
                  ),
                ),
              ),
            ),
            Expanded(
              child: BlocBuilder<SearchCubit, SearchState>(
                builder: (context, state) => _buildBody(context, state, l10n),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    SearchState state,
    AppLocalizations l10n,
  ) {
    switch (state.status) {
      case SearchStatus.initial:
        return EmptyView(
          icon: Icons.auto_stories_outlined,
          title: l10n.introTitle,
          message: l10n.introMessage,
        );
      case SearchStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case SearchStatus.empty:
        return EmptyView(
          icon: Icons.search_off,
          title: l10n.noResultsTitle,
          message: l10n.noResultsMessage,
        );
      case SearchStatus.failure:
        return ErrorView(
          failure: state.failure,
          onRetry: () => context.read<SearchCubit>().retry(),
        );
      case SearchStatus.success:
      case SearchStatus.loadingMore:
        return _ResultsView(
          state: state,
          l10n: l10n,
          scrollController: _scrollController,
          onBookTap: _openBook,
          onRetryLoadMore: () => context.read<SearchCubit>().loadMore(),
        );
    }
  }
}

class _ResultsView extends StatelessWidget {
  const _ResultsView({
    required this.state,
    required this.l10n,
    required this.scrollController,
    required this.onBookTap,
    required this.onRetryLoadMore,
  });

  final SearchState state;
  final AppLocalizations l10n;
  final ScrollController scrollController;
  final void Function(Book book) onBookTap;
  final VoidCallback onRetryLoadMore;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final showFooter =
        state.status == SearchStatus.loadingMore || state.loadMoreFailed;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (state.isFromCache) OfflineBanner(message: l10n.offlineNotice),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
          child: Text(
            l10n.resultsCount(state.totalFound),
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Expanded(
          child: ListView.separated(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            itemCount: state.books.length + (showFooter ? 1 : 0),
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              if (index >= state.books.length) {
                return _ListFooter(
                  state: state,
                  l10n: l10n,
                  onRetry: onRetryLoadMore,
                );
              }
              final book = state.books[index];
              return BookListItem(book: book, onTap: () => onBookTap(book));
            },
          ),
        ),
      ],
    );
  }
}

class _ListFooter extends StatelessWidget {
  const _ListFooter({
    required this.state,
    required this.l10n,
    required this.onRetry,
  });

  final SearchState state;
  final AppLocalizations l10n;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (state.status == SearchStatus.loadingMore) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        children: <Widget>[
          Text(
            l10n.loadMoreError,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          TextButton(onPressed: onRetry, child: Text(l10n.retry)),
        ],
      ),
    );
  }
}

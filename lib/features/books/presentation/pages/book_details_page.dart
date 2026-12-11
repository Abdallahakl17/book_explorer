import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/localization/l10n/app_localizations.dart';
import '../../../../core/widgets/failure_message.dart';
import '../../domain/entities/book.dart';
import '../cubit/book_details_cubit.dart';
import '../cubit/book_details_state.dart';
import '../widgets/book_cover.dart';

class BookDetailsPage extends StatelessWidget {
  const BookDetailsPage({required this.book, super.key});

  final Book book;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<BookDetailsCubit>(
      create: (context) => getIt<BookDetailsCubit>()..load(book.id),
      child: _BookDetailsView(book: book),
    );
  }
}

class _BookDetailsView extends StatelessWidget {
  const _BookDetailsView({required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          book.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _BookHeader(book: book),
              const SizedBox(height: 28),
              Text(l10n.aboutBook, style: theme.textTheme.titleMedium),
              const SizedBox(height: 10),
              BlocBuilder<BookDetailsCubit, BookDetailsState>(
                builder: (context, state) => _DescriptionBlock(
                  state: state,
                  l10n: l10n,
                  workId: book.id,
                ),
              ),
              const SizedBox(height: 28),
              BlocBuilder<BookDetailsCubit, BookDetailsState>(
                builder: (context, state) {
                  final subjects = state.details?.subjects ?? const <String>[];
                  if (subjects.isEmpty) return const SizedBox.shrink();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(l10n.subjects, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: <Widget>[
                          for (final subject in subjects)
                            Chip(
                              label: Text(subject),
                              visualDensity: VisualDensity.compact,
                            ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BookHeader extends StatelessWidget {
  const _BookHeader({required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final mutedStyle = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        BookCover(coverId: book.coverId, width: 112, height: 168, borderRadius: 12),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(book.title, style: theme.textTheme.titleLarge),
              const SizedBox(height: 6),
              Text(
                book.authors.isEmpty
                    ? l10n.unknownAuthor
                    : l10n.byAuthor(book.authors.join(', ')),
                style: theme.textTheme.bodyMedium,
              ),
              if (book.firstPublishYear != null) ...<Widget>[
                const SizedBox(height: 8),
                Text(l10n.firstPublished('${book.firstPublishYear}'), style: mutedStyle),
              ],
              if (book.editionCount > 0) ...<Widget>[
                const SizedBox(height: 4),
                Text(l10n.editionsCount(book.editionCount), style: mutedStyle),
              ],
              if (book.averageRating != null) ...<Widget>[
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Icon(Icons.star_rounded, size: 18, color: theme.colorScheme.tertiary),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            l10n.ratingValue(book.averageRating!.toStringAsFixed(1)),
                            style: mutedStyle,
                          ),
                          if (book.ratingCount != null && book.ratingCount! > 0)
                            Text(l10n.ratingsCount(book.ratingCount!), style: mutedStyle),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _DescriptionBlock extends StatelessWidget {
  const _DescriptionBlock({
    required this.state,
    required this.l10n,
    required this.workId,
  });

  final BookDetailsState state;
  final AppLocalizations l10n;
  final String workId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    switch (state.status) {
      case BookDetailsStatus.initial:
      case BookDetailsStatus.loading:
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 8),
          child: LinearProgressIndicator(),
        );
      case BookDetailsStatus.failure:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              failureMessage(l10n, state.failure),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => context.read<BookDetailsCubit>().load(workId),
              icon: const Icon(Icons.refresh),
              label: Text(l10n.retry),
            ),
          ],
        );
      case BookDetailsStatus.success:
        final description = state.details?.description;
        if (description == null) {
          return Text(
            l10n.noDescription,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontStyle: FontStyle.italic,
            ),
          );
        }
        return Text(
          description,
          style: theme.textTheme.bodyMedium?.copyWith(height: 1.55),
        );
    }
  }
}

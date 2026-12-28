import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/ui/ui.dart';

/// A list that grows by pages. A page that fails leaves the ones before it on screen.
@immutable
class Paged<T> {
  const Paged(this.items, {required this.more, this.loading = false, this.problem});

  final List<T> items;
  final bool more, loading;
  final Object? problem;
}

typedef PageOf<T> = ({List<T> items, bool more});

abstract class PagedNotifier<T> extends AsyncNotifier<Paged<T>> {
  /// The page that comes after [before]; called again with the same list when it failed.
  Future<PageOf<T>> page(List<T> before);

  @override
  Future<Paged<T>> build() async {
    final first = await page(const []);
    return Paged(first.items, more: first.more);
  }

  Future<void> loadMore() async {
    final now = state.value;
    if (now == null || !now.more || now.loading) return;
    state = AsyncData(Paged(now.items, more: true, loading: true));
    try {
      final next = await page(now.items);
      if (ref.mounted) state = AsyncData(Paged([...now.items, ...next.items], more: next.more));
    } catch (error) {
      if (ref.mounted) state = AsyncData(Paged(now.items, more: true, problem: error));
    }
  }
}

/// "Show more" under a list, with why the last try failed.
class MoreButton extends StatelessWidget {
  const MoreButton(this.list, {super.key, required this.onPressed});

  final Paged<Object?> list;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    if (!list.more) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (list.problem case final problem?)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  ApiFailure.from(problem).message,
                  textAlign: TextAlign.center,
                  style: context.skText.bodySm.copyWith(color: context.sk.textError),
                ),
              ),
            ),
          SkButton(label: 'Show more', variant: SkButtonVariant.secondary, loading: list.loading, onPressed: onPressed),
        ],
      ),
    );
  }
}

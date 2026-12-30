import 'package:flutter/material.dart';
import 'app_state.dart';
import 'models.dart';
import 'shared_widgets.dart';
import 'theme.dart';

class InboxScreen extends StatefulWidget {
  final AppState state;

  const InboxScreen({required this.state});

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen> {
  final TextEditingController _msgCtrl = TextEditingController();

  @override
  void dispose() {
    _msgCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final isWide = MediaQuery.of(context).size.width >= 760;
    Conversation? active;
    if (s.activeConversationId != null) {
      for (final c in s.conversations) {
        if (c.id == s.activeConversationId) {
          active = c;
          break;
        }
      }
    }

    if (isWide) {
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Row(
            children: [
              SizedBox(
                width: 340,
                child: Container(
                  decoration: const BoxDecoration(
                    border: Border(
                      right: BorderSide(color: ReWearColors.outlineVariant),
                    ),
                  ),
                  child: _buildList(s, active?.id),
                ),
              ),
              Expanded(
                child: active != null
                    ? _buildThread(s, active, showBack: false)
                    : Center(
                        child: Text(
                          s.tr.selectConversation,
                          style: const TextStyle(
                              color: ReWearColors.onSurfaceVariant),
                        ),
                      ),
              ),
            ],
          ),
        ),
      );
    }

    if (active != null && s.activeConversationId != null) {
      return _buildThread(s, active, showBack: true);
    }
    return _buildList(s, null);
  }

  Widget _buildList(AppState s, String? activeId) {
    if (s.conversations.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.forum_outlined,
                size: 44,
                color: ReWearColors.outline,
              ),
              const SizedBox(height: 12),
              Text(
                s.tr.noInboxTitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: ReWearColors.onSurface,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                s.tr.noInboxSubtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: ReWearColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 108),
      itemCount: s.conversations.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, idx) {
        final conv = s.conversations[idx];
        final selected = conv.id == activeId;
        final lastMsg =
            conv.messages.isNotEmpty ? conv.messages.last.text : '';

        return InkWell(
          onTap: () => s.selectConversation(conv.id),
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: selected ? ReWearColors.primaryFixed : Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: selected
                    ? ReWearColors.primary
                    : ReWearColors.outlineVariant,
              ),
            ),
            child: Row(
              children: [
                Stack(
                  children: [
                    ClipOval(
                      child: SafeNetImage(
                        url: conv.participantAvatar,
                        width: 48,
                        height: 48,
                      ),
                    ),
                    if (conv.unread)
                      Positioned(
                        top: 0,
                        right: 0,
                        child: Container(
                          width: 11,
                          height: 11,
                          decoration: BoxDecoration(
                            color: ReWearColors.secondary,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              conv.participantName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Text(
                            s.tr.relativeTime(conv.lastUpdated),
                            style: const TextStyle(
                              fontSize: 10.5,
                              color: ReWearColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '${conv.listingTitle} · ${formatEuro(conv.listingPrice)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: ReWearColors.primary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        lastMsg,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: ReWearColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                SafeNetImage(
                  url: conv.listingImage,
                  width: 46,
                  height: 46,
                  borderRadius: BorderRadius.circular(10),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildThread(AppState s, Conversation conv, {required bool showBack}) {
    return Column(
      children: [
        // Thread header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: const BoxDecoration(
            color: ReWearColors.surfaceLow,
            border: Border(
              bottom: BorderSide(color: ReWearColors.outlineVariant),
            ),
          ),
          child: Row(
            children: [
              if (showBack)
                IconButton(
                  onPressed: () => s.selectConversation(null),
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
              ClipOval(
                child: SafeNetImage(
                  url: conv.participantAvatar,
                  width: 38,
                  height: 38,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      conv.participantName,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      conv.participantNeighborhood,
                      style: const TextStyle(
                        fontSize: 11,
                        color: ReWearColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: () => s.openListingById(conv.listingId),
                borderRadius: BorderRadius.circular(10),
                child: SafeNetImage(
                  url: conv.listingImage,
                  width: 40,
                  height: 40,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ],
          ),
        ),

        // Messages
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            itemCount: conv.messages.length,
            itemBuilder: (_, idx) {
              final m = conv.messages[idx];
              final isMe = m.sender == 'me';
              return Align(
                alignment:
                    isMe ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  constraints: const BoxConstraints(maxWidth: 320),
                  decoration: BoxDecoration(
                    gradient: isMe ? ReWearGradients.brand : null,
                    color: isMe ? null : ReWearColors.surfaceContainer,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (m.offerAmount != null) ...[
                        Container(
                          margin: const EdgeInsets.only(bottom: 6),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: isMe
                                ? const Color(0x33FFFFFF)
                                : ReWearColors.secondaryContainer,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            s.tr.offerLine(
                              formatEuro(m.offerAmount!),
                              m.offerStatus ?? 'pending',
                            ),
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: isMe
                                  ? Colors.white
                                  : ReWearColors.secondary,
                            ),
                          ),
                        ),
                      ],
                      Text(
                        m.text,
                        style: TextStyle(
                          fontSize: 13.5,
                          color: isMe ? Colors.white : ReWearColors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        s.tr.relativeTime(m.timestamp),
                        style: TextStyle(
                          fontSize: 10,
                          color: isMe
                              ? const Color(0xB3FFFFFF)
                              : ReWearColors.onSurfaceVariant,
                        ),
                      ),
                      if (!isMe &&
                          m.offerAmount != null &&
                          m.offerStatus == 'pending') ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () {
                                  s.respondMessageOffer(
                                      conv.id, m.id, 'declined');
                                  showToast(context, s.tr.offerDeclinedToast);
                                },
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: ReWearColors.error,
                                  side: const BorderSide(
                                      color: ReWearColors.error),
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 6),
                                  minimumSize: Size.zero,
                                ),
                                child: Text(s.tr.decline,
                                    style: const TextStyle(fontSize: 12)),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () {
                                  s.respondMessageOffer(
                                      conv.id, m.id, 'accepted');
                                  showToast(context, s.tr.offerAcceptedToast);
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: ReWearColors.primary,
                                  foregroundColor: Colors.white,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 6),
                                  minimumSize: Size.zero,
                                ),
                                child: Text(s.tr.accept,
                                    style: const TextStyle(fontSize: 12)),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        ),

        // Composer
        Container(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(
              top: BorderSide(color: ReWearColors.outlineVariant),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _msgCtrl,
                  decoration: InputDecoration(
                    hintText: s.tr.writeMessageHint,
                    filled: true,
                    fillColor: ReWearColors.surfaceLow,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 11),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(999),
                      borderSide:
                          const BorderSide(color: ReWearColors.outlineVariant),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(999),
                      borderSide:
                          const BorderSide(color: ReWearColors.outlineVariant),
                    ),
                  ),
                  onSubmitted: (v) => _send(s, conv.id),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: () => _send(s, conv.id),
                style: IconButton.styleFrom(
                  backgroundColor: ReWearColors.primary,
                  foregroundColor: Colors.white,
                  fixedSize: const Size(44, 44),
                ),
                icon: const Icon(Icons.send_rounded, size: 19),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _send(AppState s, String convId) {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty) return;
    s.sendMessage(convId, text);
    _msgCtrl.clear();
  }
}

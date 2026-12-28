import React, { useState } from 'react';
import { ArrowLeft, Check, Handshake, Send } from 'lucide-react';
import { Conversation } from '../types/marketplace';
import { SafeImage } from './SafeImage';

interface InboxViewProps {
  conversations: Conversation[];
  activeConversationId: string | null;
  onSelectConversation: (id: string | null) => void;
  onSendMessage: (conversationId: string, text: string) => void;
  onRespondMessageOffer: (
    conversationId: string,
    messageId: string,
    decision: 'accepted' | 'declined',
  ) => void;
  onOpenListingById: (listingId: string) => void;
}

export const InboxView: React.FC<InboxViewProps> = ({
  conversations,
  activeConversationId,
  onSelectConversation,
  onSendMessage,
  onRespondMessageOffer,
  onOpenListingById,
}) => {
  const [draft, setDraft] = useState('');
  const activeConv =
    conversations.find((c) => c.id === activeConversationId) || null;

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    if (!activeConv || !draft.trim()) return;
    onSendMessage(activeConv.id, draft.trim());
    setDraft('');
  };

  return (
    <div className="max-w-7xl mx-auto w-full px-4 md:px-8 py-4 md:py-6">
      <div className="grid grid-cols-1 md:grid-cols-12 gap-5 min-h-[65vh]">
        {/* Thread List */}
        <section
          className={`md:col-span-4 flex flex-col gap-2.5 ${
            activeConv ? 'hidden md:flex' : 'flex'
          }`}
        >
          <div className="flex items-baseline justify-between mb-1">
            <h2 className="font-display text-lg font-bold text-on-surface">
              Messages
            </h2>
            <span className="font-display text-xs text-on-surface-variant tabular-nums">
              {conversations.filter((c) => c.unread).length} unread
            </span>
          </div>

          {conversations.map((conv) => {
            const isSelected = activeConv?.id === conv.id;
            const lastMsg = conv.messages[conv.messages.length - 1];
            return (
              <button
                key={conv.id}
                type="button"
                onClick={() => onSelectConversation(conv.id)}
                className={`text-left p-3.5 rounded-2xl border transition-all cursor-pointer flex items-center gap-3 ${
                  isSelected
                    ? 'bg-primary-fixed/40 border-primary shadow-sm'
                    : 'bg-surface-container-low border-surface-container-high/80 hover:bg-surface-container'
                }`}
              >
                <div className="relative shrink-0">
                  <SafeImage
                    src={conv.participantAvatar}
                    alt={conv.participantName}
                    className="w-12 h-12 rounded-full object-cover ring-2 ring-primary/20"
                    fallbackLabel={conv.participantName[0]}
                  />
                  {conv.unread && (
                    <span className="absolute top-0 right-0 w-3 h-3 rounded-full bg-primary border-2 border-surface" />
                  )}
                </div>

                <div className="flex-1 min-w-0">
                  <div className="flex items-center justify-between gap-2">
                    <span className="font-display text-[14px] font-semibold text-on-surface truncate">
                      {conv.participantName}
                    </span>
                    <span className="font-display text-[11px] text-outline shrink-0">
                      {conv.lastUpdated}
                    </span>
                  </div>
                  <p className="text-[12px] text-primary font-medium truncate">
                    {conv.listingTitle}
                  </p>
                  <p className="text-[12px] text-on-surface-variant truncate mt-0.5">
                    {lastMsg?.text}
                  </p>
                </div>

                <SafeImage
                  src={conv.listingImage}
                  alt={conv.listingTitle}
                  className="w-11 h-11 rounded-lg object-cover shrink-0 hidden sm:block"
                />
              </button>
            );
          })}
        </section>

        {/* Active Conversation Panel */}
        <section
          className={`md:col-span-8 rounded-2xl bg-surface-container-low border border-surface-container-high shadow-sm flex flex-col overflow-hidden ${
            activeConv ? 'flex' : 'hidden md:flex'
          }`}
        >
          {activeConv ? (
            <>
              {/* Conversation Header */}
              <div className="px-4 py-3 border-b border-surface-container-high bg-surface-container-lowest/70 flex items-center justify-between gap-3">
                <div className="flex items-center gap-3 min-w-0">
                  <button
                    type="button"
                    aria-label="Back to messages"
                    onClick={() => onSelectConversation(null)}
                    className="md:hidden w-9 h-9 rounded-full flex items-center justify-center hover:bg-surface-container text-on-surface cursor-pointer"
                  >
                    <ArrowLeft className="w-5 h-5" />
                  </button>
                  <SafeImage
                    src={activeConv.participantAvatar}
                    alt={activeConv.participantName}
                    className="w-10 h-10 rounded-full object-cover shrink-0"
                  />
                  <div className="min-w-0">
                    <h3 className="font-display text-sm font-bold text-on-surface truncate">
                      {activeConv.participantName}
                    </h3>
                    <p className="text-[11px] text-on-surface-variant truncate">
                      {activeConv.participantNeighborhood}
                    </p>
                  </div>
                </div>

                <button
                  type="button"
                  onClick={() => onOpenListingById(activeConv.listingId)}
                  className="flex items-center gap-2.5 p-1.5 pr-3 rounded-xl bg-surface-container hover:bg-surface-container-high transition-colors cursor-pointer shrink-0 max-w-[220px]"
                >
                  <SafeImage
                    src={activeConv.listingImage}
                    alt={activeConv.listingTitle}
                    className="w-9 h-9 rounded-lg object-cover shrink-0"
                  />
                  <div className="text-left min-w-0">
                    <p className="font-display text-[11px] font-semibold text-on-surface truncate">
                      {activeConv.listingTitle}
                    </p>
                    <p className="font-display text-[11px] font-bold text-primary tabular-nums">
                      €{activeConv.listingPrice}
                    </p>
                  </div>
                </button>
              </div>

              {/* Message Stream */}
              <div className="flex-1 p-4 flex flex-col gap-3 overflow-y-auto max-h-[460px]">
                {activeConv.messages.map((msg) => {
                  const isMe = msg.sender === 'me';
                  return (
                    <div
                      key={msg.id}
                      className={`flex flex-col max-w-[82%] ${
                        isMe ? 'self-end items-end' : 'self-start items-start'
                      }`}
                    >
                      <div
                        className={`rounded-2xl px-4 py-2.5 text-[14px] leading-snug shadow-sm ${
                          isMe
                            ? 'bg-primary text-on-primary rounded-br-sm'
                            : 'bg-surface-container-lowest text-on-surface border border-surface-container-high rounded-bl-sm'
                        }`}
                      >
                        {msg.offerAmount && (
                          <div
                            className={`mb-2 pb-2 border-b flex items-center justify-between gap-3 font-display text-xs font-semibold ${
                              isMe
                                ? 'border-white/25 text-accent-mint'
                                : 'border-surface-container-high text-primary'
                            }`}
                          >
                            <span className="inline-flex items-center gap-1">
                              <Handshake className="w-3.5 h-3.5" />
                              Offer €{msg.offerAmount}
                            </span>
                            {msg.offerStatus && msg.offerStatus !== 'pending' && (
                              <span className="inline-flex items-center gap-1 capitalize">
                                <Check className="w-3 h-3" />
                                {msg.offerStatus}
                              </span>
                            )}
                          </div>
                        )}
                        <p>{msg.text}</p>
                        {msg.offerAmount &&
                          !isMe &&
                          msg.offerStatus === 'pending' && (
                            <div className="mt-2.5 flex items-center gap-2">
                              <button
                                type="button"
                                onClick={() =>
                                  onRespondMessageOffer(
                                    activeConv.id,
                                    msg.id,
                                    'declined',
                                  )
                                }
                                className="h-7 px-3 rounded-full bg-surface-container text-on-surface font-display text-[11px] font-semibold cursor-pointer hover:bg-surface-container-high"
                              >
                                Decline
                              </button>
                              <button
                                type="button"
                                onClick={() =>
                                  onRespondMessageOffer(
                                    activeConv.id,
                                    msg.id,
                                    'accepted',
                                  )
                                }
                                className="h-7 px-3.5 rounded-full bg-primary text-white font-display text-[11px] font-semibold cursor-pointer hover:bg-primary-container"
                              >
                                Accept €{msg.offerAmount}
                              </button>
                            </div>
                          )}
                      </div>
                      <span className="mt-1 px-1 text-[10px] font-display text-outline">
                        {msg.timestamp}
                      </span>
                    </div>
                  );
                })}
              </div>

              {/* Composer */}
              <form
                onSubmit={handleSubmit}
                className="p-3 border-t border-surface-container-high bg-surface-container-lowest/80 flex items-center gap-2"
              >
                <input
                  type="text"
                  value={draft}
                  onChange={(e) => setDraft(e.target.value)}
                  placeholder="Write a message about pickup, fit, or price..."
                  className="flex-1 h-11 rounded-full bg-surface-container px-4 text-[14px] text-on-surface placeholder:text-outline outline-none border border-outline-variant/30 focus:border-primary"
                />
                <button
                  type="submit"
                  aria-label="Send message"
                  className="w-11 h-11 rounded-full bg-primary text-on-primary flex items-center justify-center hover:bg-primary-container active:scale-95 transition-all cursor-pointer shrink-0"
                >
                  <Send className="w-4 h-4" />
                </button>
              </form>
            </>
          ) : (
            <div className="flex-1 flex flex-col items-center justify-center p-10 text-center text-on-surface-variant">
              <p className="font-display text-base font-semibold text-on-surface">
                Select a conversation
              </p>
              <p className="text-sm mt-1">
                Negotiate offers, confirm Paris pickups, or ask sellers about measurements.
              </p>
            </div>
          )}
        </section>
      </div>
    </div>
  );
};

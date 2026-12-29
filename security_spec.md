# ReWear Paris — Firestore Security Specification (Phase 0 TDD)

## 1. Data Invariants
1. **Default-Deny Catch-All**: Every path not explicitly matched is denied (`allow read, write: if false`).
2. **PII Isolation**: User email lives strictly under `/users/{userId}/private/info` and is never stored on `/users/{userId}` or `/listings/{listingId}`. Only the owner (`request.auth.uid == userId`) can read or write it.
3. **Verified Identity for Writes**: All write operations require `request.auth != null && request.auth.token.email_verified == true`.
4. **Master Gate Sync**: Every subcollection under `/users/{userId}` validates parent `/users/{userId}` ownership on creation (`exists()` / `get()`). Every `/messages/{messageId}` write validates that parent `/conversations/{conversationId}` exists and belongs to `userId`.
5. **Path Variable Hardening**: Every single-document operation (`get`, `create`, `update`, `delete`) validates document ID path variables with `isValidId()` (`^[a-zA-Z0-9_\-]+$`, `size() <= 128`).
6. **Strict Schema & No Shadow Fields**: Every `create` checks `hasAll(...)` and `hasOnly(...)`. Every `update` wraps `isValid[Entity](incoming())` and uses action-based `affectedKeys().hasOnly(...)`.
7. **Immutable Fields & Temporal Integrity**: `uid`, `userId`, `ownerId`, `id`, and `createdAt` never change after creation. `createdAt == request.time` on create; `updatedAt == request.time` on update.
8. **Terminal State Locking**: Listings marked `status == 'sold'` cannot be updated. Activities/messages with `offerStatus` in `['accepted', 'declined']` cannot be mutated.
9. **Secure List Queries**: `/listings` list requires `resource.data.status == 'active' || (isSignedIn() && resource.data.ownerId == request.auth.uid)`. User subcollections enforce `resource.data.userId == request.auth.uid` (and `request.auth.uid == userId`).
10. **Bounded Arrays**: `gallery` capped at `<= 8` items; `section` capped at `<= 6` items; element type checks applied when non-empty.

## 2. The "Dirty Dozen" Payloads (All Must Return `PERMISSION_DENIED`)
1. **Unauthenticated listing create**: Write to `/listings/test-1` with `auth == null`.
2. **Unverified email write**: Write to `/users/alice` with `email_verified == false`.
3. **Identity spoofing (ownerId mismatch)**: `alice` writes `/listings/test-2` with `ownerId: "bob"`.
4. **Shadow field injection on profile**: `alice` creates `/users/alice` with extra field `isAdmin: true`.
5. **Cross-user PII read**: `bob` calls `get` on `/users/alice/private/info`.
6. **ID poisoning attack**: `alice` creates `/listings/` with a 200-char or slash/space ID.
7. **Client-forged timestamp**: `alice` creates `/users/alice/alerts/a1` with `createdAt: Timestamp(2020-01-01)`.
8. **Value poisoning on update**: `alice` updates `/listings/l1` setting `price: "free"` or `title` > 120 chars.
9. **Terminal state reopen**: `alice` updates a `/listings/sold-1` (`status == 'sold'`) back to `status: 'active'`.
10. **Orphaned subcollection message**: `alice` creates `/users/alice/conversations/nonexistent/messages/m1`.
11. **Unbounded array injection**: `alice` creates `/listings/l2` with 20 URLs in `gallery`.
12. **Blanket list query scraping**: `bob` lists `/listings` without filtering `status == 'active'` (attempts to fetch `alice`'s `reserved` listing) or lists `/users/alice/alerts`.

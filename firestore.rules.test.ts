/**
 * ReWear Paris — Firestore Security Rules Test Suite
 *
 * Run locally with the Firebase Emulator Suite when desired:
 *   npm i -D vitest @firebase/rules-unit-testing firebase
 *   firebase emulators:exec --only firestore "npx vitest run firestore.rules.test.ts"
 */
import { readFileSync } from 'fs';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
  RulesTestEnvironment,
} from '@firebase/rules-unit-testing';
import { doc, getDoc, getDocs, query, collection, setDoc, updateDoc, where, serverTimestamp, Timestamp } from 'firebase/firestore';
import { describe, it, beforeAll, afterAll, beforeEach } from 'vitest';

let testEnv: RulesTestEnvironment;

const ALICE_AUTH = { uid: 'alice', email: 'alice@example.com', email_verified: true };
const BOB_AUTH = { uid: 'bob', email: 'bob@example.com', email_verified: true };
const UNVERIFIED_AUTH = { uid: 'alice', email: 'alice@example.com', email_verified: false };

function validProfile(uid: string) {
  return {
    uid,
    displayName: 'Clara',
    handle: 'clara',
    neighborhood: 'Paris 3eme',
    avatarUrl: 'https://example.com/avatar.png',
    activeListingsCount: 3,
    lifetimeEarnings: 1450,
    createdAt: serverTimestamp(),
    updatedAt: serverTimestamp(),
  };
}

function validListing(id: string, ownerId: string, overrides: Record<string, unknown> = {}) {
  return {
    id,
    ownerId,
    title: 'Vintage Levis 501',
    brand: 'Levis',
    category: 'Vintage Denim',
    price: 95,
    size: 'W28',
    condition: 'Very Good',
    color: 'Indigo',
    material: 'Cotton',
    location: 'Paris 3eme',
    rating: 4.9,
    image: 'https://example.com/img.png',
    gallery: ['https://example.com/img.png'],
    description: 'Authentic 1990s Parisian denim find.',
    shippingFee: 4.9,
    sellerId: ownerId,
    sellerName: 'Clara',
    likes: 0,
    listedAt: 'Just now',
    section: ['browse'],
    readyToShip: true,
    handDelivery: true,
    priceDrop: false,
    isOwnedByUser: true,
    status: 'active',
    createdAt: serverTimestamp(),
    updatedAt: serverTimestamp(),
    ...overrides,
  };
}

describe('ReWear Paris Firestore Rules — Dirty Dozen', () => {
  beforeAll(async () => {
    testEnv = await initializeTestEnvironment({
      projectId: 'gen-lang-client-0165148269',
      firestore: {
        rules: readFileSync('firestore.rules', 'utf8'),
      },
    });
  });

  afterAll(async () => {
    await testEnv.cleanup();
  });

  beforeEach(async () => {
    await testEnv.clearFirestore();
    await testEnv.withSecurityRulesDisabled(async (ctx) => {
      const db = ctx.firestore();
      await setDoc(doc(db, 'users', 'alice'), validProfile('alice'));
      await setDoc(doc(db, 'users', 'alice', 'private', 'info'), {
        uid: 'alice',
        email: 'alice@example.com',
        updatedAt: Timestamp.now(),
      });
      await setDoc(doc(db, 'listings', 'sold-1'), validListing('sold-1', 'alice', { status: 'sold' }));
      await setDoc(doc(db, 'listings', 'reserved-1'), validListing('reserved-1', 'alice', { status: 'reserved' }));
    });
  });

  it('1. Denies unauthenticated listing create', async () => {
    const db = testEnv.unauthenticatedContext().firestore();
    await assertFails(setDoc(doc(db, 'listings', 'test-1'), validListing('test-1', 'alice')));
  });

  it('2. Denies unverified email write', async () => {
    const db = testEnv.authenticatedContext('alice', UNVERIFIED_AUTH).firestore();
    await assertFails(setDoc(doc(db, 'users', 'alice'), validProfile('alice')));
  });

  it('3. Denies identity spoofing (ownerId mismatch)', async () => {
    const db = testEnv.authenticatedContext('alice', ALICE_AUTH).firestore();
    await assertFails(setDoc(doc(db, 'listings', 'test-2'), validListing('test-2', 'bob')));
  });

  it('4. Denies shadow field injection (isAdmin: true)', async () => {
    const db = testEnv.authenticatedContext('bob', BOB_AUTH).firestore();
    await assertFails(setDoc(doc(db, 'users', 'bob'), { ...validProfile('bob'), isAdmin: true }));
  });

  it('5. Denies cross-user PII read', async () => {
    const db = testEnv.authenticatedContext('bob', BOB_AUTH).firestore();
    await assertFails(getDoc(doc(db, 'users', 'alice', 'private', 'info')));
  });

  it('6. Denies ID poisoning (oversized ID)', async () => {
    const db = testEnv.authenticatedContext('alice', ALICE_AUTH).firestore();
    const badId = 'a'.repeat(160);
    await assertFails(setDoc(doc(db, 'listings', badId), validListing(badId, 'alice')));
  });

  it('7. Denies client-forged timestamp', async () => {
    const db = testEnv.authenticatedContext('alice', ALICE_AUTH).firestore();
    await assertFails(setDoc(doc(db, 'users', 'alice', 'alerts', 'a1'), {
      id: 'a1',
      userId: 'alice',
      type: 'offer',
      title: 'Offer received',
      description: 'New offer',
      timestamp: 'Now',
      read: false,
      createdAt: Timestamp.fromDate(new Date('2020-01-01')),
      updatedAt: Timestamp.fromDate(new Date('2020-01-01')),
    }));
  });

  it('8. Denies value poisoning on update', async () => {
    const db = testEnv.authenticatedContext('alice', ALICE_AUTH).firestore();
    await assertSucceeds(setDoc(doc(db, 'listings', 'live-1'), validListing('live-1', 'alice')));
    await assertFails(updateDoc(doc(db, 'listings', 'live-1'), { price: 'free', updatedAt: serverTimestamp() }));
  });

  it('9. Denies terminal state reopen on sold listing', async () => {
    const db = testEnv.authenticatedContext('alice', ALICE_AUTH).firestore();
    await assertFails(updateDoc(doc(db, 'listings', 'sold-1'), { status: 'active', updatedAt: serverTimestamp() }));
  });

  it('10. Denies orphaned message under nonexistent conversation', async () => {
    const db = testEnv.authenticatedContext('alice', ALICE_AUTH).firestore();
    await assertFails(setDoc(doc(db, 'users', 'alice', 'conversations', 'missing', 'messages', 'm1'), {
      id: 'm1',
      userId: 'alice',
      conversationId: 'missing',
      sender: 'me',
      text: 'Bonjour!',
      timestamp: 'Now',
      createdAt: serverTimestamp(),
      updatedAt: serverTimestamp(),
    }));
  });

  it('11. Denies unbounded gallery array (> 8 items)', async () => {
    const db = testEnv.authenticatedContext('alice', ALICE_AUTH).firestore();
    const gallery = Array.from({ length: 12 }, (_, i) => `https://example.com/${i}.png`);
    await assertFails(setDoc(doc(db, 'listings', 'too-many'), validListing('too-many', 'alice', { gallery })));
  });

  it('12. Denies scraping non-active listings and other users alerts', async () => {
    const db = testEnv.authenticatedContext('bob', BOB_AUTH).firestore();
    await assertFails(getDocs(query(collection(db, 'listings'), where('status', '==', 'reserved'))));
    await assertFails(getDocs(collection(db, 'users', 'alice', 'alerts')));
  });
});

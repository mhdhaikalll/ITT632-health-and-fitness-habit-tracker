import { readFileSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
  type RulesTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  arrayUnion,
  deleteDoc,
  doc,
  getDoc,
  serverTimestamp,
  setDoc,
  updateDoc,
} from 'firebase/firestore';
import { afterAll, afterEach, beforeAll, describe, it } from 'vitest';

const here = dirname(fileURLToPath(import.meta.url));
const rulesPath = resolve(here, '../../../firebase/firestore.rules');

const OWNER = 'alice';
const OTHER = 'bob';

let env: RulesTestEnvironment;

beforeAll(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-vitalhabit',
    firestore: {
      rules: readFileSync(rulesPath, 'utf8'),
      host: '127.0.0.1',
      port: 8088,
    },
  });
});

afterEach(async () => {
  await env.clearFirestore();
});

afterAll(async () => {
  await env.cleanup();
});

const asOwner = () => env.authenticatedContext(OWNER).firestore();
const asOther = () => env.authenticatedContext(OTHER).firestore();
const asAnon = () => env.unauthenticatedContext().firestore();

function validWaterLog() {
  return {
    type: 'water',
    loggedAt: serverTimestamp(),
    dateKey: '2026-11-29',
    createdAt: serverTimestamp(),
    value: { ml: 250 },
  };
}

function validMealLog() {
  return {
    type: 'meal',
    loggedAt: serverTimestamp(),
    dateKey: '2026-11-29',
    createdAt: serverTimestamp(),
    value: {
      name: 'Oats',
      mealType: 'breakfast',
      kcal: 380,
      proteinG: 13,
      carbsG: 60,
      fatG: 7,
      source: 'off',
    },
  };
}

function validFoodCache(): {
  query: string;
  cachedAt: ReturnType<typeof serverTimestamp>;
  items: Record<string, unknown>[];
} {
  return {
    query: 'oats',
    cachedAt: serverTimestamp(),
    items: [{ name: 'Rolled oats', brand: 'Test', kcalPer100g: 380, proteinPer100g: 13 }],
  };
}

/** Seeds the owner profile with the Admin SDK (bypasses rules by design). */
async function seedProfile(uid = OWNER, extra: Record<string, unknown> = {}) {
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'users', uid), {
      displayName: 'Test',
      timezone: 'Asia/Kuala_Lumpur',
      ...extra,
    });
  });
}

describe('R1 owner reads own profile', () => {
  it('allows', async () => {
    await seedProfile();
    await assertSucceeds(getDoc(doc(asOwner(), 'users', OWNER)));
  });
});

describe('R2 cross-user access', () => {
  it('denies reading another user profile', async () => {
    await seedProfile(OTHER);
    await assertFails(getDoc(doc(asOwner(), 'users', OTHER)));
  });

  it('denies reading another user logs', async () => {
    await env.withSecurityRulesDisabled(async (ctx) => {
      await setDoc(doc(ctx.firestore(), 'users', OTHER, 'logs', 'l1'), validWaterLog());
    });
    await assertFails(getDoc(doc(asOwner(), 'users', OTHER, 'logs', 'l1')));
  });

  it('denies writing into another user logs', async () => {
    await assertFails(
      setDoc(doc(asOwner(), 'users', OTHER, 'logs', 'x'), validWaterLog()),
    );
  });
});

describe('R3 unauthenticated', () => {
  it('denies profile read', async () => {
    await seedProfile();
    await assertFails(getDoc(doc(asAnon(), 'users', OWNER)));
  });

  it('denies log write', async () => {
    await assertFails(
      setDoc(doc(asAnon(), 'users', OWNER, 'logs', 'x'), validWaterLog()),
    );
  });
});

describe('R4 client writes server-owned profile fields', () => {
  it.each(['targets', 'streak', 'location'])(
    'denies setting %s on update',
    async (field) => {
      await seedProfile();
      await assertFails(
        updateDoc(doc(asOwner(), 'users', OWNER), { [field]: { any: 'value' } }),
      );
    },
  );

  it('denies setting lastReminderDate', async () => {
    await seedProfile();
    await assertFails(
      updateDoc(doc(asOwner(), 'users', OWNER), { lastReminderDate: '2026-11-29' }),
    );
  });

  it('denies creating a profile that already contains targets', async () => {
    await assertFails(
      setDoc(doc(asOwner(), 'users', OWNER), { displayName: 'x', targets: { a: 1 } }),
    );
  });

  it('allows updating client-writable inputs', async () => {
    await seedProfile();
    await assertSucceeds(
      updateDoc(doc(asOwner(), 'users', OWNER), {
        weightKg: 71.2,
        reminderEnabled: false,
      }),
    );
  });

  it('allows arrayUnion/arrayRemove on fcmTokens', async () => {
    await seedProfile();
    await assertSucceeds(
      updateDoc(doc(asOwner(), 'users', OWNER), {
        fcmTokens: arrayUnion('token-1'),
      }),
    );
  });
});

describe('R5 valid logs', () => {
  it.each([
    ['water', validWaterLog()],
    ['meal', validMealLog()],
  ])('allows a valid %s log', async (_label, log) => {
    await assertSucceeds(setDoc(doc(asOwner(), 'users', OWNER, 'logs', 'ok'), log));
  });

  it('allows a valid workout log', async () => {
    const log = {
      type: 'workout',
      loggedAt: serverTimestamp(),
      dateKey: '2026-11-29',
      createdAt: serverTimestamp(),
      value: { activity: 'jogging', durationMin: 30, kcalBurned: 245 },
    };
    await assertSucceeds(setDoc(doc(asOwner(), 'users', OWNER, 'logs', 'w'), log));
  });

  it('allows a valid sleep and weight log', async () => {
    const sleep = {
      type: 'sleep',
      loggedAt: serverTimestamp(),
      dateKey: '2026-11-29',
      createdAt: serverTimestamp(),
      value: { hours: 7.5 },
    };
    const weight = {
      type: 'weight',
      loggedAt: serverTimestamp(),
      dateKey: '2026-11-29',
      createdAt: serverTimestamp(),
      value: { kg: 70.4 },
    };
    await assertSucceeds(setDoc(doc(asOwner(), 'users', OWNER, 'logs', 's'), sleep));
    await assertSucceeds(setDoc(doc(asOwner(), 'users', OWNER, 'logs', 'g'), weight));
  });
});

describe('R6 invalid logs', () => {
  it('denies water ml out of range', async () => {
    const log = validWaterLog();
    log.value = { ml: 99999 };
    await assertFails(setDoc(doc(asOwner(), 'users', OWNER, 'logs', 'bad'), log));
  });

  it('denies unknown type', async () => {
    const log = { ...validWaterLog(), type: 'hack' };
    await assertFails(setDoc(doc(asOwner(), 'users', OWNER, 'logs', 'bad'), log));
  });

  it('denies malformed dateKey', async () => {
    const log = { ...validWaterLog(), dateKey: '29/11/2026' };
    await assertFails(setDoc(doc(asOwner(), 'users', OWNER, 'logs', 'bad'), log));
  });

  it('denies a forged createdAt', async () => {
    const log = { ...validWaterLog(), createdAt: new Date('2020-01-01T00:00:00Z') };
    await assertFails(setDoc(doc(asOwner(), 'users', OWNER, 'logs', 'bad'), log));
  });

  it('denies extra fields in a water value', async () => {
    const log = validWaterLog();
    log.value = { ml: 250, kcal: 10 } as unknown as { ml: number };
    await assertFails(setDoc(doc(asOwner(), 'users', OWNER, 'logs', 'bad'), log));
  });

  it('denies meal with invalid source', async () => {
    const log = validMealLog();
    log.value.source = 'magic';
    await assertFails(setDoc(doc(asOwner(), 'users', OWNER, 'logs', 'bad'), log));
  });

  it('denies workout duration beyond 600', async () => {
    const log = {
      type: 'workout',
      loggedAt: serverTimestamp(),
      dateKey: '2026-11-29',
      createdAt: serverTimestamp(),
      value: { activity: 'running', durationMin: 601, kcalBurned: 10 },
    };
    await assertFails(setDoc(doc(asOwner(), 'users', OWNER, 'logs', 'bad'), log));
  });

  it('denies editing createdAt on an existing log', async () => {
    await env.withSecurityRulesDisabled(async (ctx) => {
      await setDoc(doc(ctx.firestore(), 'users', OWNER, 'logs', 'l1'), validWaterLog());
    });
    await assertFails(
      updateDoc(doc(asOwner(), 'users', OWNER, 'logs', 'l1'), {
        createdAt: serverTimestamp(),
      }),
    );
  });

  it('allows editing a log value', async () => {
    await env.withSecurityRulesDisabled(async (ctx) => {
      await setDoc(doc(ctx.firestore(), 'users', OWNER, 'logs', 'l1'), validWaterLog());
    });
    await assertSucceeds(
      updateDoc(doc(asOwner(), 'users', OWNER, 'logs', 'l1'), { 'value.ml': 500 }),
    );
  });

  it('allows deleting own log', async () => {
    await env.withSecurityRulesDisabled(async (ctx) => {
      await setDoc(doc(ctx.firestore(), 'users', OWNER, 'logs', 'l1'), validWaterLog());
    });
    await assertSucceeds(deleteDoc(doc(asOwner(), 'users', OWNER, 'logs', 'l1')));
  });
});

describe('R7 client writes daily / weekly', () => {
  it('denies writing daily', async () => {
    await assertFails(
      setDoc(doc(asOwner(), 'users', OWNER, 'daily', '2026-11-29'), { score: 100 }),
    );
  });

  it('denies writing weekly', async () => {
    await assertFails(
      setDoc(doc(asOwner(), 'users', OWNER, 'weekly', '2026-W48'), { avgScore: 90 }),
    );
  });

  it('allows reading own daily', async () => {
    await env.withSecurityRulesDisabled(async (ctx) => {
      await setDoc(doc(ctx.firestore(), 'users', OWNER, 'daily', '2026-11-29'), {
        score: 96,
      });
    });
    await assertSucceeds(getDoc(doc(asOwner(), 'users', OWNER, 'daily', '2026-11-29')));
  });
});

describe('R8 foodCache', () => {
  it('allows a signed-in write of a valid entry', async () => {
    await assertSucceeds(setDoc(doc(asOwner(), 'foodCache', 'abc123'), validFoodCache()));
  });

  it('allows any signed-in user to read', async () => {
    await env.withSecurityRulesDisabled(async (ctx) => {
      await setDoc(doc(ctx.firestore(), 'foodCache', 'abc123'), validFoodCache());
    });
    await assertSucceeds(getDoc(doc(asOther(), 'foodCache', 'abc123')));
  });

  it('denies unauthenticated write', async () => {
    await assertFails(setDoc(doc(asAnon(), 'foodCache', 'abc123'), validFoodCache()));
  });

  it('denies malformed cache (missing cachedAt)', async () => {
    const bad = validFoodCache() as Record<string, unknown>;
    delete bad.cachedAt;
    await assertFails(setDoc(doc(asOwner(), 'foodCache', 'abc123'), bad));
  });

  it('denies more than 25 items', async () => {
    const entry = validFoodCache();
    entry.items = Array.from({ length: 26 }, (_, i) => ({
      name: `Item ${i}`,
      kcalPer100g: 100,
    }));
    await assertFails(setDoc(doc(asOwner(), 'foodCache', 'abc123'), entry));
  });

  it('denies kcal above 900 per 100 g', async () => {
    const entry = validFoodCache();
    entry.items = [{ name: 'Impossible', kcalPer100g: 950 }];
    await assertFails(setDoc(doc(asOwner(), 'foodCache', 'abc123'), entry));
  });

  it('denies delete', async () => {
    await env.withSecurityRulesDisabled(async (ctx) => {
      await setDoc(doc(ctx.firestore(), 'foodCache', 'abc123'), validFoodCache());
    });
    await assertFails(deleteDoc(doc(asOwner(), 'foodCache', 'abc123')));
  });
});

describe('R9 undefined collections', () => {
  it('denies read and write to an arbitrary collection', async () => {
    await assertFails(getDoc(doc(asOwner(), 'anything', 'x')));
    await assertFails(setDoc(doc(asOwner(), 'anything', 'x'), { a: 1 }));
  });

  it('denies deleting a profile', async () => {
    await seedProfile();
    await assertFails(deleteDoc(doc(asOwner(), 'users', OWNER)));
  });
});

// Tests for ../firestore.rules, run against the Firestore emulator on this
// computer (never the real project): `npm test` in this folder.
//
// A house "h1" with two members: Ayşe (m1) and Mehmet (m2). Zeynep is signed
// in but not in the house.

import { readFileSync } from 'node:fs';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  arrayRemove,
  arrayUnion,
  collection,
  onSnapshot,
  orderBy,
  query,
  deleteDoc,
  doc,
  getDoc,
  setDoc,
  updateDoc,
  writeBatch,
} from 'firebase/firestore';

let env;

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-ogrenci-evim',
    firestore: { rules: readFileSync('../firestore.rules', 'utf8') },
  });
});

after(() => env.cleanup());

beforeEach(async () => {
  await env.clearFirestore();
  // Test data is written with the rules turned off.
  await env.withSecurityRulesDisabled(async (context) => {
    const db = context.firestore();
    await setDoc(doc(db, 'houses/h1'), {
      id: 'h1',
      name: 'Avcılar Evi',
      invite_code: 'K7Q2XM',
      created_at: 0,
      member_uids: ['ayse', 'mehmet'],
    });
    await setDoc(doc(db, 'houses/h1/members/m1'), member('m1', 'Ayşe', 'ayse'));
    await setDoc(doc(db, 'houses/h1/members/m2'), member('m2', 'Mehmet', 'mehmet'));
    await setDoc(doc(db, 'houses/h1/bills/b1'), {
      id: 'b1',
      house_id: 'h1',
      title: 'Kira',
      amount_kurus: 900000,
      created_at: 1000,
      paid_by: null,
    });
  });
});

function member(id, name, userId) {
  return { id, house_id: 'h1', name, created_at: 0, user_id: userId, left_at: null };
}

/** Firestore as seen by the signed in user [uid]. */
function as(uid) {
  return env.authenticatedContext(uid).firestore();
}

/** The two writes the app makes when [uid] (member [memberId]) leaves. */
function leave(db, memberId, uid) {
  return writeBatch(db)
    .update(doc(db, `houses/h1/members/${memberId}`), { left_at: 5000 })
    .update(doc(db, 'houses/h1'), { member_uids: arrayRemove(uid) })
    .commit();
}

describe('chore rota', () => {
  const path = 'houses/h1/chores/c1';
  const week = 604800000;
  const monday = 345600000;
  function chore() {
    const start = monday + Math.floor((Date.now() - monday) / week) * week;
    return {id: 'c1', house_id: 'h1', name: 'Bathroom', member_order: ['m1','m2'],
      start_date: start, last_done_by: null, last_done_at: null};
  }
  it('members share chores, only on-duty member can complete once', async () => {
    await assertSucceeds(setDoc(doc(as('ayse'), path), chore()));
    await assertSucceeds(getDoc(doc(as('mehmet'), path)));
    await assertFails(updateDoc(doc(as('mehmet'), path), {last_done_by: 'm2', last_done_at: Date.now()}));
    await assertFails(updateDoc(doc(as('mehmet'), path), {last_done_by: 'm1', last_done_at: Date.now()}));
    await assertSucceeds(updateDoc(doc(as('ayse'), path), {last_done_by: 'm1', last_done_at: Date.now()}));
    await assertFails(updateDoc(doc(as('ayse'), path), {last_done_by: 'm1', last_done_at: Date.now()}));
  });
  it('outsiders cannot read or write, and members cannot change the rota', async () => {
    await assertFails(setDoc(doc(as('zeynep'), path), chore()));
    await assertSucceeds(setDoc(doc(as('ayse'), path), chore()));
    await assertFails(getDoc(doc(as('zeynep'), path)));
    await assertFails(updateDoc(doc(as('zeynep'), path), {last_done_by: 'm1', last_done_at: Date.now()}));
    await assertFails(updateDoc(doc(as('mehmet'), path), {name: 'Kitchen'}));
  });
  it('members can restart the rota this week after someone joins or leaves', async () => {
    await assertSucceeds(setDoc(doc(as('ayse'), path), chore()));
    await assertSucceeds(updateDoc(doc(as('mehmet'), path), {member_order: ['m2', 'm1', 'm3']}));
    // Not a Monday, or not this week: refused.
    await assertFails(updateDoc(doc(as('mehmet'), path), {start_date: chore().start_date + 86400000}));
    await assertFails(updateDoc(doc(as('mehmet'), path), {start_date: chore().start_date - week}));
    // The same member twice: refused.
    await assertFails(updateDoc(doc(as('mehmet'), path), {member_order: ['m1', 'm1']}));
    await assertFails(updateDoc(doc(as('zeynep'), path), {member_order: ['m1']}));
  });
  it('members can delete a chore, outsiders cannot', async () => {
    await assertSucceeds(setDoc(doc(as('ayse'), path), chore()));
    await assertFails(deleteDoc(doc(as('zeynep'), path)));
    await assertSucceeds(deleteDoc(doc(as('mehmet'), path)));
  });
});

describe('leaving a house', () => {
  it('a member can leave', async () => {
    await assertSucceeds(leave(as('ayse'), 'm1', 'ayse'));
  });

  it('after leaving, the house and its bills can no longer be read', async () => {
    const db = as('ayse');
    await leave(db, 'm1', 'ayse');
    await assertFails(getDoc(doc(db, 'houses/h1')));
    await assertFails(getDoc(doc(db, 'houses/h1/bills/b1')));
  });

  it('a member cannot remove someone else from the house', async () => {
    const db = as('ayse');
    await assertFails(
      updateDoc(doc(db, 'houses/h1'), { member_uids: arrayRemove('mehmet') }),
    );
  });

  it('a member cannot remove themselves and someone else at once', async () => {
    const db = as('ayse');
    await assertFails(updateDoc(doc(db, 'houses/h1'), { member_uids: [] }));
  });

  it('someone outside the house cannot remove a member', async () => {
    const db = as('zeynep');
    await assertFails(
      updateDoc(doc(db, 'houses/h1'), { member_uids: arrayRemove('ayse') }),
    );
  });

  it('a member cannot mark someone else as left', async () => {
    const db = as('ayse');
    await assertFails(updateDoc(doc(db, 'houses/h1/members/m2'), { left_at: 5000 }));
  });

  it('leaving cannot change anything else of the member', async () => {
    const db = as('ayse');
    await assertFails(
      updateDoc(doc(db, 'houses/h1/members/m1'), { left_at: 5000, name: 'X' }),
    );
  });

  it('members are never deleted', async () => {
    await assertFails(deleteDoc(doc(as('ayse'), 'houses/h1/members/m1')));
  });
});

describe('joining a house', () => {
  it('someone can add themselves with the invite code', async () => {
    const db = as('zeynep');
    await assertSucceeds(
      updateDoc(doc(db, 'houses/h1'), { member_uids: arrayUnion('zeynep') }),
    );
  });

  it('nobody can add someone else', async () => {
    const db = as('ayse');
    await assertFails(
      updateDoc(doc(db, 'houses/h1'), { member_uids: arrayUnion('zeynep') }),
    );
  });

  it('a member who left can come back as the same member', async () => {
    const db = as('ayse');
    await leave(db, 'm1', 'ayse');
    await assertSucceeds(
      updateDoc(doc(db, 'houses/h1'), { member_uids: arrayUnion('ayse') }),
    );
    await assertSucceeds(updateDoc(doc(db, 'houses/h1/members/m1'), { left_at: null }));
  });
});

describe('bills', () => {
  it('a member can update a bill', async () => {
    const db = as('mehmet');
    await assertSucceeds(updateDoc(doc(db, 'houses/h1/bills/b1'), { paid_by: 'm2' }));
  });

  it('an update cannot change created_at (late copy of a monthly bill)', async () => {
    const db = as('mehmet');
    await assertFails(updateDoc(doc(db, 'houses/h1/bills/b1'), { created_at: 2000 }));
  });

  it('someone outside the house cannot read the bills', async () => {
    await assertFails(getDoc(doc(as('zeynep'), 'houses/h1/bills/b1')));
  });
});

describe('shopping items', () => {
  const path = 'houses/h1/shoppingItems/i1';
  const item = {id: 'i1', house_id: 'h1', name: 'Milk', added_by: 'm1',
    bought_by: null, created_at: 1000};
  it('members can share, buy and remove items', async () => {
    await assertSucceeds(setDoc(doc(as('ayse'), path), item));
    await assertSucceeds(getDoc(doc(as('mehmet'), path)));
    await assertSucceeds(updateDoc(doc(as('mehmet'), path), {bought_by: 'm2'}));
    await assertSucceeds(deleteDoc(doc(as('ayse'), path)));
  });
  it('another signed-in member sees live list changes without reloading', async () => {
    const observer = query(collection(as('mehmet'), 'houses/h1/shoppingItems'),
      orderBy('created_at'));
    let notify;
    let state;
    let error;
    const unsubscribe = onSnapshot(observer, (snapshot) => {
      state = snapshot.docs.map((d) => d.data());
      notify?.();
    }, (cause) => {
      error = cause;
      notify?.();
    });
    async function waitFor(predicate) {
      if (error) throw error;
      if (state && predicate(state)) return;
      await new Promise((resolve, reject) => {
        const timer = setTimeout(() => reject(new Error('Live shopping update timed out')), 3000);
        notify = () => {
          if (error || (state && predicate(state))) {
            clearTimeout(timer);
            notify = undefined;
            if (error) reject(error);
            else resolve();
          }
        };
        notify();
      });
    }
    try {
      await waitFor((items) => items.length === 0);
      await assertSucceeds(setDoc(doc(as('ayse'), path), item));
      await waitFor((items) => items.some((i) => i.id === 'i1' && i.name === 'Milk'));
      await assertSucceeds(updateDoc(doc(as('ayse'), path), {bought_by: 'm1'}));
      await waitFor((items) => items.some((i) => i.id === 'i1' && i.bought_by === 'm1'));
      await assertSucceeds(deleteDoc(doc(as('ayse'), path)));
      await waitFor((items) => items.length === 0);
    } finally {
      unsubscribe();
    }
  });

  it('outsiders and impersonation are denied', async () => {
    await assertSucceeds(setDoc(doc(as('ayse'), path), item));
    await assertFails(getDoc(doc(as('zeynep'), path)));
    await assertFails(updateDoc(doc(as('zeynep'), path), {bought_by: 'm1'}));
    await assertFails(deleteDoc(doc(as('zeynep'), path)));
    await assertFails(updateDoc(doc(as('mehmet'), path), {bought_by: 'm1'}));
    await assertFails(updateDoc(doc(as('mehmet'), path), {house_id: 'h2'}));
    await assertFails(setDoc(doc(as('zeynep'), 'houses/h1/shoppingItems/i2'),
      {...item, id: 'i2'}));
  });
});

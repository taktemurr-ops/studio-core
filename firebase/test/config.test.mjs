// Uzak yapılandırma (config/{doc}) kuralları — Firestore emülatörü.
import { readFileSync } from 'node:fs';
import { after, before, describe, test } from 'node:test';
import { assertFails, assertSucceeds, initializeTestEnvironment } from '@firebase/rules-unit-testing';
import { doc, getDoc, setDoc } from 'firebase/firestore';

const [host, port] = (process.env.FIRESTORE_EMULATOR_HOST || '127.0.0.1:8080').split(':');
let env;
before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-studio-core',
    firestore: { host, port: Number(port), rules: readFileSync(new URL('../firestore.rules', import.meta.url), 'utf8') },
  });
});
after(async () => env?.cleanup());

describe('config/{doc}', () => {
  test('herkes okur, kimse uygulamadan yazamaz', async () => {
    await env.withSecurityRulesDisabled((c) => setDoc(doc(c.firestore(), 'config/live_events'), { json: '{"v":1}' }));
    await assertSucceeds(getDoc(doc(env.unauthenticatedContext().firestore(), 'config/live_events')));
    await assertSucceeds(getDoc(doc(env.authenticatedContext('ali').firestore(), 'config/live_events')));
    await assertFails(setDoc(doc(env.authenticatedContext('ali').firestore(), 'config/live_events'), { json: '{}' }));
    await assertFails(setDoc(doc(env.unauthenticatedContext().firestore(), 'config/x'), { json: '{}' }));
  });
});

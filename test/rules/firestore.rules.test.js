const assert = require('assert');
const fs = require('fs');
const path = require('path');
const {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} = require('@firebase/rules-unit-testing');

const projectId = 'demo-agenda';
const rules = fs.readFileSync(path.join(__dirname, '..', '..', 'firestore.rules'), 'utf8');

let testEnv;

function taskData(ownerId, title = 'Tarea válida') {
  return {
    id: 'task-1',
    ownerId,
    title,
    status: 'pending',
    dueDate: new Date('2026-12-21T00:00:00Z'),
    createdAt: new Date('2026-12-20T00:00:00Z'),
    updatedAt: new Date('2026-12-20T00:00:00Z'),
  };
}

before(async () => {
  testEnv = await initializeTestEnvironment({
    projectId,
    firestore: {
      rules,
      host: '127.0.0.1',
      port: 8085,
    },
  });
});

after(async () => {
  if (testEnv) await testEnv.cleanup();
});

beforeEach(async () => {
  await testEnv.clearFirestore();
  await testEnv.withSecurityRulesDisabled(async (context) => {
    await context.firestore().doc('tasks/task-1').set(taskData('uid-a'));
  });
});

describe('Reglas de seguridad de tasks', () => {
  it('A puede leer su propia tarea', async () => {
    await assertSucceeds(testEnv.authenticatedContext('uid-a').firestore().doc('tasks/task-1').get());
  });

  it('B no puede leer la tarea de A', async () => {
    await assertFails(testEnv.authenticatedContext('uid-b').firestore().doc('tasks/task-1').get());
  });

  it('B no puede listar tareas sin filtrar por ownerId', async () => {
    await assertFails(testEnv.authenticatedContext('uid-b').firestore().collection('tasks').get());
  });

  it('A puede crear una tarea válida', async () => {
    await assertSucceeds(
      testEnv.authenticatedContext('uid-a').firestore().doc('tasks/task-nueva').set(taskData('uid-a', 'Nueva tarea')),
    );
  });

  it('rechaza un título vacío al crear', async () => {
    await assertFails(
      testEnv.authenticatedContext('uid-a').firestore().doc('tasks/task-2').set(taskData('uid-a', '')),
    );
  });

  it('rechaza crear una tarea con ownerId ajeno', async () => {
    await assertFails(
      testEnv.authenticatedContext('uid-b').firestore().doc('tasks/task-3').set(taskData('uid-a')),
    );
  });

  it('B no puede marcar como completa ni borrar la tarea de A', async () => {
    const dbB = testEnv.authenticatedContext('uid-b').firestore();
    await assertFails(dbB.doc('tasks/task-1').update({ status: 'complete' }));
    await assertFails(dbB.doc('tasks/task-1').delete());
  });

  it('A puede marcar como completa y borrar su tarea', async () => {
    const dbA = testEnv.authenticatedContext('uid-a').firestore();
    await assertSucceeds(dbA.doc('tasks/task-1').update({ status: 'complete', updatedAt: new Date() }));
    await assertSucceeds(dbA.doc('tasks/task-1').delete());
  });

  it('un usuario sin autenticar no puede leer', async () => {
    await assertFails(testEnv.unauthenticatedContext().firestore().doc('tasks/task-1').get());
  });

  it('colecciones no declaradas permanecen cerradas', async () => {
    await assertFails(testEnv.authenticatedContext('uid-a').firestore().collection('secretos').get());
  });
});

assert.ok(true);

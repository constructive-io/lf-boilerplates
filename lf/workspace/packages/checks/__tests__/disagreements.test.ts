import { getConnections, PgTestClient } from 'pgsql-test';

let db: PgTestClient;
let pg: PgTestClient;
let teardown: () => Promise<void>;

beforeAll(async () => {
  ({ pg, db, teardown } = await getConnections());
});

afterAll(async () => {
  await teardown();
});

beforeEach(async () => {
  await pg.beforeEach();
  await db.beforeEach();
});

afterEach(async () => {
  await db.afterEach();
  await pg.afterEach();
});

const log = (source: string, time: number, value: number) =>
  pg.query('SELECT lf.append($1, $2, $3, $4, 0, $5)', ['demo', source, 'sum', time, value]);

describe('checks.disagreements', () => {
  it('is empty when every replica logged the same value at each tag', async () => {
    await log('r1', 1000, 1);
    await log('r2', 1000, 1);
    await log('r1', 2000, 3);
    await log('r2', 2000, 3);
    const { rows } = await pg.query('SELECT * FROM checks.disagreements');
    expect(rows).toEqual([]);
  });

  it('names the tag and the values when two replicas differ', async () => {
    await log('r1', 1000, 1);
    await log('r2', 1000, 2);
    const { rows } = await pg.query(
      'SELECT logical_time::int AS logical_time, logged FROM checks.disagreements'
    );
    expect(rows).toEqual([{ logical_time: 1000, logged: { r1: 1, r2: 2 } }]);
  });

  it('names the tag where a replica logged nothing', async () => {
    await log('r1', 1000, 1);
    await log('r2', 1000, 1);
    await log('r1', 2000, 3);
    const { rows } = await pg.query(
      'SELECT logical_time::int AS logical_time, logged FROM checks.disagreements'
    );
    expect(rows).toEqual([{ logical_time: 2000, logged: { r1: 3 } }]);
  });
});

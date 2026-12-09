const request = require('supertest');

describe('structured request logging', () => {
  let app;
  let logSpy;
  let originalLogSetting;

  beforeEach(() => {
    originalLogSetting = process.env.LOG_REQUESTS;
    process.env.LOG_REQUESTS = 'true';
    jest.resetModules();
    app = require('../src/app');
    app.get('/test-error', (req, res) => res.status(500).end());
    logSpy = jest.spyOn(console, 'log').mockImplementation(() => {});
  });

  afterEach(() => {
    logSpy.mockRestore();
    if (originalLogSetting === undefined) delete process.env.LOG_REQUESTS;
    else process.env.LOG_REQUESTS = originalLogSetting;
  });

  const loggedLines = () => logSpy.mock.calls.map(([line]) => JSON.parse(line));

  test('writes one JSON line per request with route, status and duration', async () => {
    await request(app).get('/health?token=secret');

    const [line] = loggedLines();
    expect(loggedLines()).toHaveLength(1);
    expect(line).toMatchObject({
      level: 'info',
      method: 'GET',
      route: '/health',
      path: '/health',
      status: 200,
    });
    expect(typeof line.duration_ms).toBe('number');
    expect(JSON.stringify(line)).not.toContain('secret');
  });

  test('logs 5xx responses at error level and 4xx at warn level', async () => {
    await request(app).get('/test-error');
    await request(app).get('/add/x/1');

    expect(loggedLines().map((l) => [l.status, l.level])).toEqual([
      [500, 'error'],
      [400, 'warn'],
    ]);
  });

  test('does not log Prometheus scrapes of /metrics', async () => {
    await request(app).get('/metrics');

    expect(logSpy).not.toHaveBeenCalled();
  });
});

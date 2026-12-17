const TEST_MEASUREMENTS = [
  { type: 'latency', numPackets: 10 },
  { type: 'download', bytes: 100_000, count: 3, bypassMinDuration: true },
  { type: 'upload', bytes: 100_000, count: 3, bypassMinDuration: true },
  { type: 'download', bytes: 1_000_000, count: 3 },
  { type: 'upload', bytes: 1_000_000, count: 3 },
  { type: 'download', bytes: 10_000_000, count: 2 },
  { type: 'upload', bytes: 5_000_000, count: 2 }
];

const roundMetric = value => Number.isFinite(Number(value))
  ? Math.round(Number(value) * 10) / 10
  : null;

export async function startInternetSpeedTest({ onProgress } = {}) {
  if (typeof window === 'undefined' || !window.navigator?.onLine) {
    throw new Error('O dispositivo parece estar sem conexão com a internet.');
  }

  const { default: SpeedTest } = await import('@cloudflare/speedtest');
  const test = new SpeedTest({
    autoStart: false,
    measurements: TEST_MEASUREMENTS,
    measureDownloadLoadedLatency: false,
    measureUploadLoadedLatency: false,
    abortRequestDuration: 15_000,
    abortTestDuration: 45_000
  });

  let cancelled = false;
  let lastError = '';
  const promise = new Promise((resolve, reject) => {
    test.onResultsChange = ({ type } = {}) => {
      const labels = {
        latency: 'Medindo latência...',
        download: 'Medindo download...',
        upload: 'Medindo upload...'
      };
      onProgress?.(labels[type] || 'Analisando a conexão...');
    };
    test.onError = (message, status) => {
      lastError = [message, status ? `HTTP ${status}` : ''].filter(Boolean).join(' - ');
      console.warn('[internet-speed-test]', lastError);
    };
    test.onFinish = results => {
      if (cancelled) return;
      const downloadBps = results.getDownloadBandwidth();
      const uploadBps = results.getUploadBandwidth();
      const latency = results.getUnloadedLatency();
      const jitter = results.getUnloadedJitter();
      const payload = {
        downloadMbps: roundMetric(Number(downloadBps) / 1_000_000),
        uploadMbps: roundMetric(Number(uploadBps) / 1_000_000),
        latencyMs: roundMetric(latency),
        jitterMs: roundMetric(jitter),
        durationMs: results.getTotalDurationMs?.() || null
      };
      if ([payload.downloadMbps, payload.uploadMbps, payload.latencyMs].every(value => value === null)) {
        reject(new Error(lastError || 'Não foi possível obter resultados desta conexão.'));
        return;
      }
      resolve(payload);
    };
    try {
      onProgress?.('Preparando o teste...');
      test.play();
    } catch (error) {
      reject(error);
    }
  });

  return {
    promise,
    cancel() {
      cancelled = true;
      test.pause();
    }
  };
}

#!/usr/bin/env node

/**
 * Feishu Chat File Downloader
 *
 * Downloads file attachments from Feishu chat messages via the
 * Feishu Open API message resource endpoint.
 *
 * Usage:
 *   node download.js <message_id> <file_key> [output_path]
 *
 * Environment:
 *   FEISHU_APP_ID      - Feishu app ID (required)
 *   FEISHU_APP_SECRET  - Feishu app secret (required)
 *
 * Output (stdout):
 *   A single JSON line:
 *     {"status":"success","saved_path":"...","file_size_kb":123.4}
 *     {"status":"error","message":"..."}
 */

const https = require('https');
const fs = require('fs');
const path = require('path');

// ── Config ──────────────────────────────────────────────────────
const BASE_URL = 'https://open.feishu.cn';
const DEFAULT_OUTPUT_DIR = '/tmp/openclaw/';

// ── HTTP Helper ─────────────────────────────────────────────────

function fetch(url, options = {}) {
  return new Promise((resolve, reject) => {
    const parsed = new URL(url);
    const opts = {
      hostname: parsed.hostname,
      port: parsed.port || 443,
      path: parsed.pathname + parsed.search,
      method: options.method || 'GET',
      headers: options.headers || {},
    };

    const req = https.request(opts, (res) => {
      const chunks = [];
      res.on('data', (chunk) => chunks.push(chunk));
      res.on('end', () => {
        const body = Buffer.concat(chunks);
        if (res.statusCode >= 200 && res.statusCode < 300) {
          const contentType = res.headers['content-type'] || '';
          if (contentType.includes('application/json') || contentType.includes('text/plain')) {
            try {
              const json = JSON.parse(body.toString('utf-8'));
              if (json.code !== undefined && json.code !== 0) {
                reject(new Error(`API error: ${json.code} — ${json.msg}`));
                return;
              }
              resolve({ headers: res.headers, data: body, json });
              return;
            } catch (_) { /* not JSON, treat as binary */ }
          }
          resolve({ headers: res.headers, data: body });
        } else {
          let msg = `HTTP ${res.statusCode}`;
          try {
            const errJson = JSON.parse(body.toString('utf-8'));
            msg += `: ${errJson.msg || body.toString('utf-8').slice(0, 200)}`;
          } catch (_) {
            msg += `: ${body.toString('utf-8').slice(0, 200)}`;
          }
          reject(new Error(msg));
        }
      });
    });

    req.on('error', reject);
    req.setTimeout(30000, () => { req.destroy(); reject(new Error('Request timeout')); });

    if (options.body) req.write(options.body);
    req.end();
  });
}

// ── Auth ────────────────────────────────────────────────────────

async function getTenantAccessToken(appId, appSecret) {
  const body = JSON.stringify({ app_id: appId, app_secret: appSecret });
  const res = await fetch(`${BASE_URL}/open-apis/auth/v3/tenant_access_token/internal`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json; charset=utf-8' },
    body,
  });
  if (!res.json || !res.json.tenant_access_token) {
    throw new Error('Failed to obtain tenant_access_token');
  }
  return res.json.tenant_access_token;
}

// ── Download Resource ───────────────────────────────────────────

async function downloadResource(messageId, fileKey, token, type = 'file') {
  const url = `${BASE_URL}/open-apis/im/v1/messages/${encodeURIComponent(messageId)}/resources/${encodeURIComponent(fileKey)}?type=${encodeURIComponent(type)}`;

  const res = await fetch(url, {
    method: 'GET',
    headers: { Authorization: `Bearer ${token}` },
  });

  let filename = `${messageId}_${fileKey}`;
  const contentDisposition = res.headers['content-disposition'];
  if (contentDisposition) {
    const match = contentDisposition.match(/filename\*?=(?:UTF-8'')?["']?([^"'\s;]+)/i);
    if (match) filename = decodeURIComponent(match[1]);
  }

  const contentType = res.headers['content-type'] || '';
  const extMap = {
    'image/jpeg': '.jpg', 'image/png': '.png', 'image/gif': '.gif', 'image/webp': '.webp',
    'application/pdf': '.pdf',
    'application/vnd.openxmlformats-officedocument.presentationml.presentation': '.pptx',
    'application/vnd.openxmlformats-officedocument.wordprocessingml.document': '.docx',
    'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet': '.xlsx',
    'application/zip': '.zip', 'text/plain': '.txt',
    'audio/mpeg': '.mp3', 'audio/ogg': '.ogg',
    'video/mp4': '.mp4',
  };

  let ext = path.extname(filename) || extMap[contentType] || detectExtFromBuffer(res.data) || '.bin';

  return { data: res.data, filename, ext };
}

// ── File Type Detection (magic bytes) ──────────────────────────

function detectExtFromBuffer(buf) {
  if (!buf || buf.length < 4) return null;
  if (buf[0] === 0x25 && buf[1] === 0x50 && buf[2] === 0x44 && buf[3] === 0x46) return '.pdf';
  if (buf[0] === 0x89 && buf[1] === 0x50 && buf[2] === 0x4E && buf[3] === 0x47) return '.png';
  if (buf[0] === 0xFF && buf[1] === 0xD8) return '.jpg';
  if (buf[0] === 0x47 && buf[1] === 0x49 && buf[2] === 0x46) return '.gif';
  if (buf[0] === 0x50 && buf[1] === 0x4B && buf[2] === 0x03 && buf[3] === 0x04) return '.zip';
  return null;
}

// ── File Helpers ────────────────────────────────────────────────

function ensureDir(dirPath) {
  if (!fs.existsSync(dirPath)) fs.mkdirSync(dirPath, { recursive: true });
}

// ── Result Helpers ──────────────────────────────────────────────

function success(savedPath, fileSizeBytes) {
  const result = {
    status: 'success',
    saved_path: savedPath,
    file_size_kb: parseFloat((fileSizeBytes / 1024).toFixed(1)),
  };
  console.log(JSON.stringify(result));
}

function fail(message) {
  console.log(JSON.stringify({ status: 'error', message }));
}

// ── Main ────────────────────────────────────────────────────────

async function main() {
  const args = process.argv.slice(2);
  if (args.length < 2) {
    console.error('Usage: node download.js <message_id> <file_key> [output_path]');
    fail('Missing required arguments: message_id and file_key');
    process.exit(1);
  }

  const [messageId, fileKey] = args;
  const outputDir = args[2] || DEFAULT_OUTPUT_DIR;
  const appId = process.env.FEISHU_APP_ID;
  const appSecret = process.env.FEISHU_APP_SECRET;

  if (!appId || !appSecret) {
    fail('FEISHU_APP_ID and FEISHU_APP_SECRET environment variables must be set');
    process.exit(1);
  }

  const token = await getTenantAccessToken(appId, appSecret);
  const { data, filename, ext } = await downloadResource(messageId, fileKey, token);

  let finalName = filename;
  if (!path.extname(finalName)) finalName = finalName + ext;

  ensureDir(outputDir);
  const outputPath = path.join(outputDir, finalName);
  fs.writeFileSync(outputPath, data);

  success(outputPath, data.length);
}

main().catch((err) => {
  fail(err.message);
  process.exit(1);
});

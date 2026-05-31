# Feishu Downloader

Download file attachments from Feishu chat messages.

## When to Invoke

When the user asks to download/save a file from Feishu.

## Required Parameters

- message_id — from event.message.message_id
- file_key — from event.message.content (parse JSON, extract file_key)

If either is missing, ask the user.

## How to Execute

  node scripts/download.js <message_id> <file_key> [output_path]

## Environment

- FEISHU_APP_ID
- FEISHU_APP_SECRET

## Output

Stdout is a single JSON line:

  {"status":"success","saved_path":"/tmp/openclaw/x.pdf"}
  {"status":"error","message":"..."}

Parse it and report saved_path or the error to the user.

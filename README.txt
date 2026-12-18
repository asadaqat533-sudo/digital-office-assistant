DIGITAL OFFICE ASSISTANT — PHASE 1
==================================

WHAT THIS VERSION DOES
- Opens a small Windows desktop app.
- Connects only to your local Ollama service at http://localhost:11434.
- Automatically selects an installed model, preferring:
  qwen2.5:7b-instruct, qwen2.5:7b-instruct-64k, then qwen3:4b.
- Scans C:\Digital_Office and displays folders and files with total counts.
- Passes a limited sample of the latest scanned inventory to local AI chat, so it can answer questions about the scan.
- Exports the displayed inventory to a CSV file when you choose a save location.
- Provides a local AI chat window.

WHAT IT DOES NOT DO
- Does not rename, move, delete, overwrite, or edit files.
- Does not upload data to a cloud service.
- Does not install software or download models.

HOW TO RUN
1. Extract this ZIP to a normal folder, for example Desktop\Digital_Office_Assistant_Phase1.
2. Make sure Ollama is installed and running.
3. Double-click START_Digital_Office_Assistant.bat.
4. Click "Scan Digital Office" to list files.
5. Use "Export Inventory CSV" if you want a spreadsheet copy.
6. Type a question in the bottom box and press Enter or click Send to Local AI.

IF OLLAMA IS NOT CONNECTED
- Open Ollama from the Start menu or system tray.
- Click "Retry Connection" in the assistant.
- No API key or paid service is required.

SAFETY
This is Phase 1 and intentionally read-only. The app can scan files and create a CSV only when you explicitly choose a save location. It does not change existing files.

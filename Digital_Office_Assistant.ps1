# Digital Office Assistant - Phase 1
# Local-only, read-only assistant for Windows + Ollama.
# It can scan C:\Digital_Office, display an inventory, export CSV, and chat with Ollama.
# It does NOT rename, move, delete, overwrite, or upload files.

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$ErrorActionPreference = "Stop"
$script:OllamaBase = "http://localhost:11434"
$script:Root = "C:\Digital_Office"
$script:Model = $null
$script:InventoryContext = "Inventory abhi scan nahi hui."

$form = New-Object System.Windows.Forms.Form
$form.Text = "Digital Office Assistant - Phase 1 (Local / Read Only)"
$form.Size = New-Object System.Drawing.Size(1050, 760)
$form.MinimumSize = New-Object System.Drawing.Size(850, 620)
$form.StartPosition = "CenterScreen"
$form.Font = New-Object System.Drawing.Font("Segoe UI", 9)
$form.BackColor = [System.Drawing.Color]::FromArgb(246, 248, 251)

$header = New-Object System.Windows.Forms.Label
$header.Text = "DIGITAL OFFICE ASSISTANT"
$header.Font = New-Object System.Drawing.Font("Segoe UI", 16, [System.Drawing.FontStyle]::Bold)
$header.Location = New-Object System.Drawing.Point(18, 14)
$header.Size = New-Object System.Drawing.Size(600, 32)
$form.Controls.Add($header)

$status = New-Object System.Windows.Forms.Label
$status.Text = "Checking local Ollama connection..."
$status.Location = New-Object System.Drawing.Point(20, 50)
$status.Size = New-Object System.Drawing.Size(980, 24)
$status.ForeColor = [System.Drawing.Color]::DarkSlateGray
$form.Controls.Add($status)

$scanButton = New-Object System.Windows.Forms.Button
$scanButton.Text = "Scan Digital Office"
$scanButton.Location = New-Object System.Drawing.Point(20, 86)
$scanButton.Size = New-Object System.Drawing.Size(160, 34)
$form.Controls.Add($scanButton)

$exportButton = New-Object System.Windows.Forms.Button
$exportButton.Text = "Export Inventory CSV"
$exportButton.Location = New-Object System.Drawing.Point(190, 86)
$exportButton.Size = New-Object System.Drawing.Size(170, 34)
$exportButton.Enabled = $false
$form.Controls.Add($exportButton)

$folderLabel = New-Object System.Windows.Forms.Label
$folderLabel.Text = "Folder: $script:Root"
$folderLabel.Location = New-Object System.Drawing.Point(380, 93)
$folderLabel.Size = New-Object System.Drawing.Size(600, 24)
$form.Controls.Add($folderLabel)

$inventorySummary = New-Object System.Windows.Forms.Label
$inventorySummary.Text = "Inventory abhi scan nahi hui. Scan Digital Office par click karein."
$inventorySummary.Location = New-Object System.Drawing.Point(20, 124)
$inventorySummary.Size = New-Object System.Drawing.Size(990, 22)
$form.Controls.Add($inventorySummary)

$inventory = New-Object System.Windows.Forms.DataGridView
$inventory.Location = New-Object System.Drawing.Point(20, 150)
$inventory.Size = New-Object System.Drawing.Size(990, 212)
$inventory.Anchor = "Top,Left,Right"
$inventory.ReadOnly = $true
$inventory.AllowUserToAddRows = $false
$inventory.AllowUserToDeleteRows = $false
$inventory.AutoSizeColumnsMode = "Fill"
$inventory.SelectionMode = "FullRowSelect"
$inventory.BackgroundColor = [System.Drawing.Color]::White
[void]$inventory.Columns.Add("Name", "Name")
[void]$inventory.Columns.Add("Extension", "Type")
[void]$inventory.Columns.Add("SizeKB", "Size (KB)")
[void]$inventory.Columns.Add("Modified", "Last modified")
[void]$inventory.Columns.Add("Path", "Full path")
$form.Controls.Add($inventory)

$chatTitle = New-Object System.Windows.Forms.Label
$chatTitle.Text = "LOCAL AI CHAT"
$chatTitle.Font = New-Object System.Drawing.Font("Segoe UI", 11, [System.Drawing.FontStyle]::Bold)
$chatTitle.Location = New-Object System.Drawing.Point(20, 375)
$chatTitle.Size = New-Object System.Drawing.Size(300, 25)
$form.Controls.Add($chatTitle)

$chat = New-Object System.Windows.Forms.TextBox
$chat.Location = New-Object System.Drawing.Point(20, 405)
$chat.Size = New-Object System.Drawing.Size(990, 235)
$chat.Anchor = "Top,Bottom,Left,Right"
$chat.Multiline = $true
$chat.ReadOnly = $true
$chat.ScrollBars = "Vertical"
$chat.BackColor = [System.Drawing.Color]::White
$chat.Font = New-Object System.Drawing.Font("Consolas", 9)
$form.Controls.Add($chat)

$prompt = New-Object System.Windows.Forms.TextBox
$prompt.Location = New-Object System.Drawing.Point(20, 650)
$prompt.Size = New-Object System.Drawing.Size(820, 32)
$prompt.Anchor = "Bottom,Left,Right"
$form.Controls.Add($prompt)

$send = New-Object System.Windows.Forms.Button
$send.Text = "Send to Local AI"
$send.Location = New-Object System.Drawing.Point(850, 648)
$send.Size = New-Object System.Drawing.Size(160, 34)
$send.Anchor = "Bottom,Right"
$form.Controls.Add($send)

$note = New-Object System.Windows.Forms.Label
$note.Text = "READ-ONLY: scan + CSV export + local chat only. No file rename, move, delete, overwrite, or cloud upload."
$note.Location = New-Object System.Drawing.Point(20, 695)
$note.Size = New-Object System.Drawing.Size(990, 22)
$note.Anchor = "Bottom,Left,Right"
$note.ForeColor = [System.Drawing.Color]::DarkGreen
$form.Controls.Add($note)

function Add-ChatLine([string]$Who, [string]$Message) {
    $chat.AppendText("`r`n$Who`: $Message`r`n")
}

function Get-LocalModel {
    $tags = Invoke-RestMethod -Uri "$script:OllamaBase/api/tags" -TimeoutSec 5
    $names = @($tags.models | ForEach-Object { $_.name })
    foreach ($candidate in @("qwen2.5:7b-instruct", "qwen2.5:7b-instruct-64k", "qwen3:4b")) {
        if ($names -contains $candidate) { return $candidate }
    }
    if ($names.Count -gt 0) { return $names[0] }
    throw "Ollama is running, but no local models were found."
}

function Test-Ollama {
    try {
        $script:Model = Get-LocalModel
        $status.Text = "CONNECTED | Local model: $script:Model | No cloud API"
        $status.ForeColor = [System.Drawing.Color]::DarkGreen
        Add-ChatLine "SYSTEM" "Ollama connected. Model: $script:Model. Assistant is read-only."
        return $true
    } catch {
        $status.Text = "NOT CONNECTED | Start Ollama, then click Retry Connection. No cloud service is used."
        $status.ForeColor = [System.Drawing.Color]::DarkRed
        Add-ChatLine "SYSTEM" "Ollama not reachable at localhost:11434. Start Ollama and retry."
        return $false
    }
}

$retryButton = New-Object System.Windows.Forms.Button
$retryButton.Text = "Retry Connection"
$retryButton.Location = New-Object System.Drawing.Point(20, 86)
$retryButton.Size = New-Object System.Drawing.Size(160, 34)
$retryButton.Visible = $false
$form.Controls.Add($retryButton)

$scanButton.Add_Click({
    try {
        if (-not (Test-Path -LiteralPath $script:Root -PathType Container)) {
            [System.Windows.Forms.MessageBox]::Show("Folder not found: $script:Root", "Digital Office")
            return
        }
        $inventory.Rows.Clear()
        $folders = @(Get-ChildItem -LiteralPath $script:Root -Directory -Recurse -Force -ErrorAction SilentlyContinue)
        $files = @(Get-ChildItem -LiteralPath $script:Root -File -Recurse -Force -ErrorAction SilentlyContinue)

        foreach ($folder in $folders) {
            [void]$inventory.Rows.Add($folder.Name, "Folder", "", $folder.LastWriteTime.ToString("yyyy-MM-dd HH:mm"), $folder.FullName)
        }
        foreach ($file in $files) {
            $size = [math]::Round($file.Length / 1KB, 2)
            [void]$inventory.Rows.Add($file.Name, "File ($($file.Extension))", $size, $file.LastWriteTime.ToString("yyyy-MM-dd HH:mm"), $file.FullName)
        }

        $entryCount = $folders.Count + $files.Count
        $inventorySummary.Text = "Folders: $($folders.Count)   |   Files: $($files.Count)   |   Total entries: $entryCount   |   Root: $script:Root"
        $script:InventoryContext = @(
            "LATEST READ-ONLY INVENTORY for $script:Root"
            "Folders: $($folders.Count)"
            "Files: $($files.Count)"
            "Total entries: $entryCount"
        ) -join [Environment]::NewLine
        $sampleRows = @($inventory.Rows | Select-Object -First 150)
        if ($sampleRows.Count -gt 0) {
            $script:InventoryContext += [Environment]::NewLine + "First $($sampleRows.Count) entries (Name | Type | Full path):"
            foreach ($row in $sampleRows) {
                $script:InventoryContext += [Environment]::NewLine + "- $($row.Cells[0].Value) | $($row.Cells[1].Value) | $($row.Cells[4].Value)"
            }
        }
        if ($entryCount -gt 150) {
            $script:InventoryContext += [Environment]::NewLine + "Only the first 150 entries are included in chat context; the grid and CSV contain the full accessible inventory."
        }
        $exportButton.Enabled = ($entryCount -gt 0)
        Add-ChatLine "SYSTEM" "Scan complete. Folders: $($folders.Count); files: $($files.Count). No files changed."
        $status.Text = "SCAN COMPLETE | $($folders.Count) folders | $($files.Count) files | Local model: $script:Model"
    } catch {
        [System.Windows.Forms.MessageBox]::Show($_.Exception.Message, "Scan error")
    }
})

$exportButton.Add_Click({
    try {
        $dialog = New-Object System.Windows.Forms.SaveFileDialog
        $dialog.Filter = "CSV files (*.csv)|*.csv"
        $dialog.FileName = "Digital_Office_Inventory_$(Get-Date -Format yyyy-MM-dd).csv"
        if ($dialog.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
            $rows = foreach ($row in $inventory.Rows) {
                if (-not $row.IsNewRow) {
                    [pscustomobject]@{
                        Name = $row.Cells[0].Value
                        Type = $row.Cells[1].Value
                        SizeKB = $row.Cells[2].Value
                        LastWriteTime = $row.Cells[3].Value
                        FullPath = $row.Cells[4].Value
                    }
                }
            }
            $rows | Export-Csv -LiteralPath $dialog.FileName -NoTypeInformation -Encoding UTF8
            Add-ChatLine "SYSTEM" "Inventory CSV exported to: $($dialog.FileName)"
        }
    } catch {
        [System.Windows.Forms.MessageBox]::Show($_.Exception.Message, "Export error")
    }
})

$sendAction = {
    $question = $prompt.Text.Trim()
    if ([string]::IsNullOrWhiteSpace($question)) { return }
    if (-not $script:Model) {
        Add-ChatLine "SYSTEM" "Ollama is not connected. Click Retry Connection first."
        return
    }
    $prompt.Clear()
    Add-ChatLine "YOU" $question
    $send.Enabled = $false
    $scanButton.Enabled = $false
    $retryButton.Enabled = $false
    $status.Text = "LOCAL AI IS THINKING..."
    try {
        $systemPrompt = @"
You are the Digital Office Assistant. By default reply in simple Roman Urdu using Latin letters only; never use Urdu script. If the user writes fully in English, reply in simple English. Be concise, professional, practical, and honest. The app supplies the latest scanned inventory below when available. Use those facts to answer inventory questions; clearly say if no scan has been run. The inventory is read-only and may include only accessible items. This app can scan folders/files and export CSV only. Never claim to rename, move, delete, edit, or back up anything. Never ask for PowerShell prompt text or continuation markers. Do not claim internet access.
"@
        $payload = @{
            model = $script:Model
            stream = $false
            messages = @(
                @{ role = "system"; content = $systemPrompt },
                @{ role = "user"; content = ($script:InventoryContext + [Environment]::NewLine + [Environment]::NewLine + "USER QUESTION: " + $question) }
            )
            options = @{ temperature = 0.3 }
        } | ConvertTo-Json -Depth 8
        $response = Invoke-RestMethod -Uri "$script:OllamaBase/api/chat" -Method Post -ContentType "application/json" -Body $payload -TimeoutSec 180
        Add-ChatLine "LOCAL AI" ([string]$response.message.content)
        $status.Text = "CONNECTED | $script:Model | Local only"
    } catch {
        Add-ChatLine "ERROR" $_.Exception.Message
        $status.Text = "LOCAL AI REQUEST FAILED | Check Ollama"
    } finally {
        $send.Enabled = $true
        $scanButton.Enabled = $true
        $retryButton.Enabled = $true
        $prompt.Focus()
    }
}
$send.Add_Click($sendAction)
$prompt.Add_KeyDown({
    if ($_.KeyCode -eq [System.Windows.Forms.Keys]::Enter) {
        $_.SuppressKeyPress = $true
        & $sendAction
    }
})
$retryButton.Add_Click({
    $retryButton.Visible = $false
    $scanButton.Visible = $true
    [void](Test-Ollama)
})

$connected = Test-Ollama
if (-not $connected) {
    $scanButton.Visible = $false
    $retryButton.Visible = $true
}

[void]$form.ShowDialog()

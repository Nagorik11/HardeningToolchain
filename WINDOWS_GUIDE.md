# Windows Security Toolkit - PowerShell Edition

This is the Windows-native equivalent of the Linux Security Toolkit, designed for system hardening and AI-ready auditing on Windows environments.

## 🚀 Key Features

- **Invoke-RamOptimizer**: Monitors and optimizes system memory usage.
- **Get-NetstatMonitor**: Auditor of active network connections.
- **Apply-WindowsHardening**: 
    - Enforces Windows Defender real-time protection.
    - Enables Firewall on all profiles.
    - Disables vulnerable SMBv1 protocol.
    - Sets UAC to the highest security level.
- **AI-Ready Exports**: 
    - `pentest-AI-ready.json`: Full system audit for AI analysis.
    - `system-context-AI.json`: Contextual system metadata for LLMs.

## 🛠️ Requirements

- Windows 10/11 or Windows Server.
- PowerShell 5.1 or later.
- Run as **Administrator**.

## 📦 Usage

1. **Open PowerShell as Administrator**.
2. **Navigate** to the project directory.
3. **Execute** the script:
   ```powershell
   Set-ExecutionPolicy RemoteSigned -Scope Process
   .\scaffolding.ps1
   ```

## 🧠 AI Workflow

1. Run **Option 4 (Run Self Pentest)** to generate the audit report.
2. Provide the `pentest-AI-ready.json` file to your AI assistant for remediation advice.
3. Apply fixes using **Option 3 (Apply Windows Hardening)** or follow the AI's custom advice.

---
*Note: This script is designed for security professionals and administrators.*

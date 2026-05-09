# Linux & Windows Security Toolkit - Monolithic Edition

A comprehensive, cross-platform security suite for hardening, monitoring, and AI-driven automated remediation.

- **Linux**: `scaffolding.sh`
- **Windows**: `scaffolding.ps1`

## 🚀 Key Features

- **Monolithic Architecture**: No directory clutter. A single `scaffolding.sh` contains all functionality.
- **RAM Optimizer**: Background daemon that monitors memory pressure and automatically clears caches or kills hogs.
- **Netstat Monitor**: Detects new listening ports in real-time and blocks IPs with excessive connection counts.
- **Message Queue**: A secure FIFO-based communication system for inter-service alerts and automated actions.
- **Deep Hardening**: Automated tuning of 20+ kernel parameters (sysctl) and strict authentication policies (PAM/fail2ban).
- **AI Operations Layer**:
    - JSON results export for machine-readable analysis.
    - AI Patch Engine: Rule-based inference to automatically remediate discovered vulnerabilities.
    - System Context Export: Prepare data for deep analysis by external LLMs.
    - **[See the AI Inference Guide](AI_INFERENCE.md)** for details on the reasoning logic.

## 🛠️ Requirements

- Linux OS (Tested on Kali/Debian/Ubuntu).
- Root privileges (`sudo`).
- Basic tools: `curl`, `wget`, `bash`.

## 📦 Installation & Usage

1. **Download & Prepare**:
   ```bash
   chmod +x scaffolding.sh
   ```

2. **Run the Toolkit**:
   ```bash
   sudo ./scaffolding.sh
   ```

3. **Export Mode (Optional)**:
   If you need to generate individual module files for redistribution:
   ```bash
   bash scaffolding.sh --export
   ```

## 🧠 AI Workflow

The toolkit is designed for an autonomous security loop:

1. **Analyze**: Run **Option 11 (Self Pentest)** to generate a JSON report.
2. **Consult**: Run **Option 12 -> 1 (Export Context)** to gather system data.
3. **Remediate**: Run **Option 12 -> 2 (AI Patch Engine)** to apply automated fixes based on the data.

## 🔧 Maintenance

- **Status Check**: Run `check-services` or `security-toolkit status`.
- **Logs**: Located in `/var/log/`:
    - `ram-optimizer.log`
    - `netstat-monitor.log`
    - `message-queue.log`
    - `pentest-AI-ready.json`

## ⚖️ License

MIT License - Use at your own risk for security auditing and hardening.
# HardeningToolchain

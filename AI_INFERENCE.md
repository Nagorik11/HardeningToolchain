# AI Inference & Automated Patching Guide

The Linux Security Toolkit features a specialized "AI Operations" layer designed to bridge the gap between security auditing and automated remediation.

## 🔄 The AI Loop

The toolkit implements a continuous security loop:

1. **Information Gathering**: **Option 11** runs Nmap and Lynis, exporting results to `pentest-AI-ready.json`.
2. **Context Enrichment**: **Option 12-1** exports system metadata (kernel, services, logs) to `system-context-AI.json`.
3. **Reasoning Layer**: The `ai_patch_engine` function parses the exported JSON data.
4. **Autonomous Remediation**: Targeted security patches are applied based on the "inferred" risk level.

---

## 🧠 The Reasoning Layer

The toolkit uses a **heuristic-based reasoning layer** that translates scan data into security actions. It evaluates the system state using the following logic:

### 1. Network Risk Inference
- **Input**: `nmap_open_ports` array from the JSON report.
- **Logic**: If the count of open ports exceeds a safety threshold (5), the engine infers a high exposure risk.
- **Action**: Automatically installs and configures `UFW` (Uncomplicated Firewall) with a "Default Deny" policy.

### 2. Specialized Vulnerability Matching
- **Input**: `lynis_warnings` and `lynis_suggestions` array.
- **Logic**: Searches for specific vulnerability identifiers (e.g., `DBS-1820` for insecure MongoDB).
- **Action**: Applies targeted remediation for that specific finding (e.g., deep hardening for database access).

### 3. Cumulative Risk Assessment
- **Input**: Total count of Lynis suggestions.
- **Logic**: If the system displays a large number of unresolved issues (>10), the engine infers a "High Risk" environment.
- **Action**: Triggers **Deep Hardening**, applying kernel sysctl protections and stricter authentication policies automatically.

---

## 📡 External AI Integration

The **System Context Export** feature provides a standardized dataset for use with Advanced Large Language Models (LLMs).

### What is exported?
- **Base64 Logs**: Recent system logs for pattern and anomaly analysis.
- **Service Mesh**: A list of all running and enabled daemons.
- **Kernel State**: Version and core architecture information for compatibility checks.

### Recommended AI Workflow:
1. Run **Option 12-1** in the toolkit menu.
2. Provide the generated `system-context-AI.json` to your AI (e.g. Antigravity or Gemini).
3. Use the prompt: *"Analyze this system context and identify any non-standard security risks not covered by basic hardening."*

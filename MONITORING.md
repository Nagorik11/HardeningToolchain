# Service Monitoring Guide - Linux Security Toolkit

This guide explains how to oversee and verify the status of the security daemons installed by the monolithic toolkit.

## 📊 Quick Status Commands

The toolkit installs two primary commands for quick oversight (ensure you have run **Option 10** in the main menu):

### `check-services`
The most visual way to check status. It provides:
- Color-coded **ACTIVE/INACTIVE** status for all daemons.
- The **last log entry** for each service to show recent activity.

### `security-toolkit status`
Uses `systemctl` to list the units and their immediate status.

---

## 📜 Log Analysis

Each service maintains a dedicated log file in `/var/log/`. Use `tail -f` for real-time monitoring:

- **RAM Optimizer**: `tail -f /var/log/ram-optimizer.log`
  - *Key Indicators*: Swappiness adjustments, cache drops, and "CRITICAL" RAM warnings.
- **Netstat Monitor**: `tail -f /var/log/netstat-monitor.log`
  - *Key Indicators*: Blocking of malicious IPs and "NEW PORT LISTENING" alerts.
- **Message Queue**: `tail -f /var/log/message-queue.log`
  - *Key Indicators*: SSH failed password triggers and automated firewall actions.

---

## ⚙️ Advanced Systemd Management

If you need deeper control, use standard `systemctl` commands:

### Status & Logs
```bash
# Detailed status for a specific service
sudo systemctl status ram-optimizer.service
sudo systemctl status netstat-monitor.service
sudo systemctl status msg-queue.service

# Full journal logs (useful for deep troubleshooting)
sudo journalctl -u ram-optimizer.service -f
```

### Control
```bash
# Restart a service after configuration changes
sudo systemctl restart netstat-monitor.service

# Manually stop a service
sudo systemctl stop ram-optimizer.service
```

## 🔍 Security Verification Checklist
1. **Firewall**: Ensure rules are active (`sudo ufw status`).
2. **Ports**: Verified with **Option 11 (Self Pentest)** frequently.
3. **Queue**: Failed login attempts should trigger a message in the Message Queue log.

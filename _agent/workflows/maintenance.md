---
description: How to monitor and maintain the security services
---
1. To check the real-time status of all security daemons:
   `check-services`
2. To see the status of a specific toolkit component:
   `security-toolkit status`
3. To view logs for a specific service:
   `tail -f /var/log/ram-optimizer.log`
   `tail -f /var/log/netstat-monitor.log`
4. To uninstall all components:
   Run `sudo ./scaffolding.sh` and select **Option 13 (Uninstall All)**.

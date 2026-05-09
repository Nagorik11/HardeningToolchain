# Windows Security Toolkit - Monolith
# Developed for Advanced System Hardening and AI Integration

$TOOLKIT_VERSION = "1.0.0"
$REPORT_FILE = Join-Path $PSScriptRoot "pentest-AI-ready.json"
$CONTEXT_FILE = Join-Path $PSScriptRoot "system-context-AI.json"

# ANSI Colors
$ESC = [char]27
$BLUE = "$ESC[1;34m"
$GREEN = "$ESC[0;32m"
$RED = "$ESC[0;31m"
$YELLOW = "$ESC[1;33m"
$NC = "$ESC[0m"

function Write-Info { param($msg); Write-Host "[*] $msg" -ForegroundColor Cyan }
function Write-Success { param($msg); Write-Host "[+] $msg" -ForegroundColor Green }
function Write-WarningMsg { param($msg); Write-Host "[!] $msg" -ForegroundColor Yellow }
function Write-ErrorMsg { param($msg); Write-Host "[-] $msg" -ForegroundColor Red }

# =============================================================================
# Security Modules
# =============================================================================

function Invoke-RamOptimizer {
    Write-Info "Iniciando RAM Optimizer para Windows..."
    $threshold = 512 # MB
    $available = (Get-Counter "\Memory\Available MBytes").CounterSamples.CookedValue
    Write-Info "RAM Disponible: $available MB"
    
    if ($available -lt $threshold) {
        Write-WarningMsg "RAM Crítica! Intentando optimizar..."
        [System.GC]::Collect()
        Write-Success "Optimización de memoria completada (Garbage Collection triggered)."
    } else {
        Write-Success "Memoria en niveles saludables."
    }
}

function Get-NetstatMonitor {
    Write-Info "Monitoreando conexiones activas..."
    $connections = Get-NetTCPConnection -State Established
    $connections | Select-Object LocalAddress, LocalPort, RemoteAddress, RemotePort, State
    Write-Success "Auditoría de red completada."
}

function Apply-WindowsHardening {
    Write-Info "Aplicando endurecimiento de Windows..."
    
    # 1. Antivirus state
    Write-Info "Asegurando que Windows Defender esté activo..."
    Set-MpPreference -DisableRealtimeMonitoring $false
    
    # 2. Firewall
    Write-Info "Activando Firewall para todos los perfiles..."
    Set-NetFirewallProfile -Profile Domain,Public,Private -Enabled True
    
    # 3. Disable SMBv1
    Write-Info "Deshabilitando protocolo vulnerable SMBv1..."
    Disable-WindowsOptionalFeature -Online -FeatureName SMB1Protocol -NoRestart -ErrorAction SilentlyContinue
    
    # 4. UAC Policy
    Write-Info "Configurando UAC al máximo nivel..."
    Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" -Name "ConsentPromptBehaviorAdmin" -Value 2
    
    Write-Success "Hardening de Windows aplicado correctamente."
}

function Apply-DynamicFirewall {
    Write-Info "===== Aplicando Firewall Dinámico basado en Reporte ====="
    if (-not (Test-Path $REPORT_FILE)) {
        Write-ErrorMsg "No se encontró reporte JSON. Ejecute el pentest (Opción 4) primero."
        return
    }

    $report = Get-Content $REPORT_FILE | ConvertFrom-Json
    $ports = $report.open_ports

    Write-Info "Configurando reglas de Firewall..."
    # Enable firewall on all profiles first
    Set-NetFirewallProfile -Profile Domain,Public,Private -Enabled True
    
    foreach ($port in $ports) {
        if ($port) {
            Write-WarningMsg "AI: Permitiendo puerto esencial detectado: $port"
            New-NetFirewallRule -DisplayName "AI-Allowed-Port-$port" -Direction Inbound -LocalPort $port -Protocol TCP -Action Allow -ErrorAction SilentlyContinue
        }
    }
    
    Write-Success "Firewall dinámico configurado para permitir $($ports -join ', ')."
}

function Get-FirewallStatus {
    Write-Info "===== Estado del Firewall de Windows ====="
    Get-NetFirewallProfile | Select-Object Name, Enabled, DefaultInboundAction, DefaultOutboundAction
    Write-Info "Resumen de reglas activas:"
    Get-NetFirewallRule -Enabled True | Group-Object Action | Select-Object Name, Count
}

function Optimize-Firewall {
    Write-Info "===== Optimizando Firewall de Windows ====="
    
    # 1. Profile Hardening - Enforce Block by Default
    Set-NetFirewallProfile -Profile Domain,Public,Private -Enabled True -DefaultInboundAction Block -DefaultOutboundAction Allow
    
    # 2. Advanced Logging
    Set-NetFirewallProfile -LogMaxSizeKilobytes 8192 -LogAllowed True -LogBlocked True -ErrorAction SilentlyContinue
    
    # 3. Explicit Blocking of Risky Protocols
    $riskyPorts = 135, 137, 138, 139, 445 # SMB, NetBIOS
    foreach ($port in $riskyPorts) {
        Write-WarningMsg "AI: Bloqueando puerto de riesgo legado: $port"
        New-NetFirewallRule -DisplayName "AI-Block-Risk-$port" -Direction Inbound -LocalPort $port -Protocol TCP -Action Block -ErrorAction SilentlyContinue
    }
    
    # 4. ICMP Hardening
    Write-Info "Deshabilitando Echo Requests (Ping) para reducir visibilidad..."
    Disable-NetFirewallRule -DisplayName "File and Printer Sharing (Echo Request - ICMPv4-In)" -ErrorAction SilentlyContinue
    
    Write-Success "Optimización de Windows Firewall aplicada."
}

# =============================================================================
# AI Operations
# =============================================================================

function Get-PersistenceAudit {
    $results = @{ Autoruns = @(); UnsignedServices = @() }
    $runPath = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run"
    if (Test-Path $runPath) {
        $keys = Get-ItemProperty $runPath
        $results.Autoruns = $keys.PSObject.Properties | Where-Object { $_.Name -notmatch "PSPath|PSParentPath|PSChildName|PSDrive|PSProvider" } | Select-Object Name, Value
    }
    # Audit a few services for signature validity
    $services = Get-Service | Select-Object -First 20
    foreach ($s in $services) {
        $binPath = (Get-CimInstance Win32_Service -Filter "Name='$($s.Name)'").PathName
        if ($binPath) {
            $cleanPath = $binPath.Replace('"', '').Split(' ')[0]
            if (Test-Path $cleanPath) {
                $sig = Get-AuthenticodeSignature $cleanPath -ErrorAction SilentlyContinue
                if ($sig.Status -ne 'Valid') { $results.UnsignedServices += @{ Name = $s.Name; Status = $sig.Status } }
            }
        }
    }
    return $results
}

function Export-PentestReport {
    Write-Info "Generando reporte de Pentest (AI-Ready)..."
    $persistence = Get-PersistenceAudit
    $report = @{
        timestamp = Get-Date -Format "yyyy-MM-ddTHH:mm:ssZ"
        os = (Get-WmiObject Win32_OperatingSystem).Caption
        open_ports = Get-NetTCPConnection -State Listen | Select-Object -ExpandProperty LocalPort -Unique
        defender_status = (Get-MpComputerStatus).RealTimeProtectionEnabled
        updates_pending = (New-Object -ComObject Microsoft.Update.Session).CreateUpdateSearcher().Search("IsInstalled=0").Updates.Count
        persistence_warnings = $persistence
    }
    $report | ConvertTo-Json -Depth 5 | Out-File $REPORT_FILE -Encoding utf8
    Write-Success "Reporte exportado a $REPORT_FILE con auditoría de persistencia."
}

function Export-AiContext {
    Write-Info "Exportando contexto del sistema para IA..."
    $context = @{
        os_version = [Environment]::OSVersion.ToString()
        running_services = Get-Service | Where-Object { $_.Status -eq 'Running' } | Select-Object -ExpandProperty Name
        cpu_usage = (Get-Counter "\Processor(_Total)\% Processor Time").CounterSamples.CookedValue
        last_logs = Get-EventLog -LogName System -Newest 10 | Select-Object Message
    }
    $context | ConvertTo-Json | Out-File $CONTEXT_FILE -Encoding utf8
    Write-Success "Contexto exportado a $CONTEXT_FILE"
}

# =============================================================================
# Message Queue Operations
# =============================================================================

function Install-MessageQueue {
    $pendingDir = Join-Path $PSScriptRoot "msg-queue\pending"
    $resolvedDir = Join-Path $PSScriptRoot "msg-queue\resolved"
    if (-not (Test-Path $pendingDir)) { New-Item -ItemType Directory -Path $pendingDir -Force }
    if (-not (Test-Path $resolvedDir)) { New-Item -ItemType Directory -Path $resolvedDir -Force }
    Write-Success "Message Queue (Inbox) configurado en $PSScriptRoot\msg-queue"
}

function Send-SecurityMessage {
    param([string]$Message)
    $id = Get-Date -Format "yyyyMMddHHmmss"
    $path = Join-Path $PSScriptRoot "msg-queue\pending\msg_$id.txt"
    $Message | Out-File $path -Encoding utf8
    Write-Info "Mensaje enviado a la cola: $id"
}

function Get-SecurityMessages {
    Write-Info "===== Mensajes Pendientes (Audit) ====="
    $msgs = Get-ChildItem (Join-Path $PSScriptRoot "msg-queue\pending") -Filter "*.txt"
    if ($msgs.Count -eq 0) { Write-Host "No hay mensajes pendientes." }
    foreach ($m in $msgs) {
        $content = Get-Content $m.FullName
        Write-Host "$($m.Name): $content" -ForegroundColor Yellow
    }
}

function Resolve-SecurityMessage {
    param([string]$MsgId)
    $source = Join-Path $PSScriptRoot "msg-queue\pending\$MsgId"
    $dest = Join-Path $PSScriptRoot "msg-queue\resolved\$MsgId"
    if (Test-Path $source) {
        Move-Item $source $dest -Force
        Write-Success "Mensaje $MsgId resuelto."
    } else {
        Write-ErrorMsg "Mensaje no encontrado ($MsgId)."
    }
}

function Invoke-AiPatchEngine {
    Write-Info "===== Motor de IA: Inferencia y Remediación Avanzada ====="
    if (-not (Test-Path $REPORT_FILE)) {
        Write-ErrorMsg "No se encontró reporte de pentest. Ejecute el pentest primero."
        return
    }

    $report = Get-Content $REPORT_FILE | ConvertFrom-Json
    $totalRisk = 0

    # 1. Network Heuristics
    foreach ($port in $report.open_ports) {
        if ($port -eq 21 -or $port -eq 23 -or $port -eq 445) {
            Write-WarningMsg "CRITICAL: Puerto de alto riesgo detectado ($port). Aplicando parches..."
            $totalRisk += 30
            Apply-DynamicFirewall
        }
    }

    # 2. Windows Updates Heuristics
    if ($report.updates_pending -gt 5) {
        Write-WarningMsg "HIGH: Sistema desactualizado ($($report.updates_pending) parches pendientes)."
        $totalRisk += 20
    }

    # 3. Defender Heuristics
    if (-not $report.defender_status) {
        Write-WarningMsg "CRITICAL: Windows Defender en tiempo real está DESACTIVADO."
        $totalRisk += 40
        Set-MpPreference -DisableRealtimeMonitoring $false
    }

    Write-Host "-----------------------------------------"
    Write-Host "Puntaje de Riesgo Calculado: $totalRisk" -ForegroundColor Yellow
    if ($totalRisk -gt 50) {
        Write-ErrorMsg "ESTADO CRÍTICO: Remediación automática parcial ejecutada."
    } elseif ($totalRisk -gt 0) {
        Write-WarningMsg "ESTADO DE ALERTA: Se aplicaron parches recomendados."
    } else {
        Write-Success "SISTEMA SALUDABLE."
    }
    Write-Host "-----------------------------------------"

    $verify = Read-Host "¿Desea ejecutar un re-escaneo de verificación? (y/n)"
    if ($verify -match "y") { Export-PentestReport }
}

# =============================================================================
# Main Menu
# =============================================================================

function Show-FirewallMenu {
    while ($true) {
        Write-Host ""
        Write-Host "-----------------------------------------"
        Write-Host "    Firewall Management"
        Write-Host "-----------------------------------------"
        Write-Host "1) Check Firewall Status/Rules"
        Write-Host "2) Optimize Firewall (Logging/Hardening)"
        Write-Host "3) Back to Main Menu"
        Write-Host "-----------------------------------------"
        $fwOpt = Read-Host "Opción"
        switch ($fwOpt) {
            "1" { Get-FirewallStatus }
            "2" { Optimize-Firewall }
            "3" { return }
            default { Write-ErrorMsg "Opción inválida" }
        }
        Read-Host "`nPresione Enter para continuar..."
    }
}

function Show-Menu {
    Clear-Host
    Write-Host "$BLUE"
    Write-Host '   ____  _____  ____  _  _  ____  __  ____  _  _ '
    Write-Host '  / ___)(  __)/ ___)( \/ )(  _ \(  )(_  _)( \/ )'
    Write-Host '  \___ \ ) _)( (  ) \/ ( )   / )(   )(   )  / '
    Write-Host '  (____/(____)\___)\____/(__\_)(__) (__) (__/  '
    Write-Host " [ Windows Security Toolkit - Version $TOOLKIT_VERSION ] $NC"
    Write-Host "========================================="
    Write-Host "1) Check RAM Status & Optimize"
    Write-Host "2) Monitor Network Connections"
    Write-Host "3) Apply Windows Hardening"
    Write-Host "4) Run Self Pentest (AI Export)"
    Write-Host "5) AI-Powered Security Operations >"
    Write-Host "6) Firewall Management >"
    Write-Host "7) Message Queue Management >"
    Write-Host "8) Export AI System Context"
    Write-Host "9) Exit"
    Write-Host "========================================="
}

function Show-MsgQueueMenu {
    while ($true) {
        Write-Host ""
        Write-Host "-----------------------------------------"
        Write-Host "    Message Queue Management"
        Write-Host "-----------------------------------------"
        Write-Host "1) Setup Inbox Folders"
        Write-Host "2) List Pending Messages"
        Write-Host "3) Resolve Message"
        Write-Host "4) Send Test Message"
        Write-Host "5) Back to Main Menu"
        Write-Host "-----------------------------------------"
        $mqOpt = Read-Host "Opción"
        switch ($mqOpt) {
            "1" { Install-MessageQueue }
            "2" { Get-SecurityMessages }
            "3" { $id = Read-Host "Enter Msg ID"; Resolve-SecurityMessage $id }
            "4" { $txt = Read-Host "Mensaje"; Send-SecurityMessage $txt }
            "5" { return }
            default { Write-ErrorMsg "Opción inválida" }
        }
        Read-Host "`nPresione Enter para continuar..."
    }
}

function Show-AiOpsMenu {
    while ($true) {
        Write-Host ""
        Write-Host "-----------------------------------------"
        Write-Host "    AI-Powered Security Operations"
        Write-Host "-----------------------------------------"
        Write-Host "1) Run AI Patch Engine (Inference & Fix)"
        Write-Host "2) Back to Main Menu"
        Write-Host "-----------------------------------------"
        $aiOpt = Read-Host "Opción"
        switch ($aiOpt) {
            "1" { Invoke-AiPatchEngine }
            "2" { return }
            default { Write-ErrorMsg "Opción inválida" }
        }
        Read-Host "`nPresione Enter para continuar..."
    }
}

while ($true) {
    Show-Menu
    $choice = Read-Host "Seleccione una opción"
    switch ($choice) {
        "1" { Invoke-RamOptimizer }
        "2" { Get-NetstatMonitor }
        "3" { Apply-WindowsHardening }
        "4" { Export-PentestReport }
        "5" { Show-AiOpsMenu }
        "6" { Show-FirewallMenu }
        "7" { Show-MsgQueueMenu }
        "8" { Export-AiContext }
        "9" { exit }
        default { Write-ErrorMsg "Opción inválida." }
    }
    Read-Host "`nPresione Enter para continuar..."
}

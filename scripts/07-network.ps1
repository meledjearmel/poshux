# =========================
# 🌐 NETWORK UTILITIES
# =========================

# Vérification curl
if (-not (Get-Command curl -ErrorAction SilentlyContinue)) {
    Write-Host ""
    Write-Host "⚠️  curl n'est pas disponible" -ForegroundColor Yellow
    Write-Host "   Pour installer curl:" -ForegroundColor Gray
    Write-Host ""
    Write-Host "   winget install cURL.cURL" -ForegroundColor Cyan  
    Write-Host ""
}

# =========================
# 🔍 PORT SCANNING
# =========================

function ports {
    param(
        [string]$hostname = "localhost",
        [int]$start = 1,
        [int]$end = 1024
    )
    
    if ($hostname -eq "localhost" -and $start -eq 1 -and $end -eq 1024) {
        Write-Host "Usage: ports [hostname] [start-port] [end-port]" -ForegroundColor Yellow
        Write-Host "  Exemple: ports 192.168.1.1 1 65535" -ForegroundColor Gray
        return
    }
    
    Write-Host "🔍 Scan des ports $start-$end sur $hostname..." -ForegroundColor Cyan
    Write-Host ""
    
    $openPorts = @()
    $start..$end | ForEach-Object {
        if (Test-NetConnection $hostname -Port $_ -WarningAction SilentlyContinue -InformationLevel Quiet) {
            $openPorts += $_
            Write-Host "✓ Port $_ ouvert" -ForegroundColor Green
        }
    }
    
    Write-Host ""
    Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Cyan
    Write-Host "Total: $($openPorts.Count) port(s) ouvert(s)" -ForegroundColor Yellow
    Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Cyan
}

function ports-common {
    param([string]$hostname = "localhost")
    
    Write-Host "🔎 Scan des ports courants sur $hostname..." -ForegroundColor Cyan
    
    $commonPorts = @(22, 80, 443, 3306, 5432, 6379, 8080, 8443, 9200, 27017)
    $openPorts = @()
    
    $commonPorts | ForEach-Object {
        if (Test-NetConnection $hostname -Port $_ -WarningAction SilentlyContinue -InformationLevel Quiet) {
            $openPorts += $_
            $service = switch ($_) {
                22 { "SSH" }
                80 { "HTTP" }
                443 { "HTTPS" }
                3306 { "MySQL" }
                5432 { "PostgreSQL" }
                6379 { "Redis" }
                8080 { "HTTP Alt" }
                8443 { "HTTPS Alt" }
                9200 { "Elasticsearch" }
                27017 { "MongoDB" }
                default { "Unknown" }
            }
            Write-Host "✓ Port $_ ($service)" -ForegroundColor Green
        }
    }
}

# =========================
# 🌐 HTTP REQUESTS
# =========================

function headers { 
    param([string]$url)
    
    if (-not $url) {
        Write-Host "Usage: headers [url]" -ForegroundColor Yellow
        return
    }
    
    Write-Host "📋 Headers HTTP pour: $url" -ForegroundColor Cyan
    Write-Host ""
    curl -I $url
}

function http { 
    param([string]$url)
    
    if (-not $url) {
        Write-Host "Usage: http [url]" -ForegroundColor Yellow
        return
    }
    
    Write-Host "📡 Requête GET: $url" -ForegroundColor Cyan
    Write-Host ""
    curl $url
}

function http-post {
    param(
        [string]$url,
        [Hashtable]$data
    )
    
    if (-not $url) {
        Write-Host "Usage: http-post [url] [data]" -ForegroundColor Yellow
        return
    }
    
    Write-Host "📤 Requête POST: $url" -ForegroundColor Cyan
    curl -X POST -H "Content-Type: application/json" -d ($data | ConvertTo-Json) $url
}

function http-status {
    param([string]$url)
    
    if (-not $url) {
        Write-Host "Usage: http-status [url]" -ForegroundColor Yellow
        return
    }
    
    Write-Host "🔍 Status HTTP: $url" -ForegroundColor Cyan
    (curl -I -s $url | Select-Object -First 1) -match "HTTP/\d\.\d (\d+)" | Out-Null
    Write-Host "$($matches[0])" -ForegroundColor Green
}

# =========================
# 🌐 DNS
# =========================

function dns { 
    param([string]$domain)
    
    if (-not $domain) {
        Write-Host "Usage: dns [domain]" -ForegroundColor Yellow
        return
    }
    
    Write-Host "🔍 DNS resolution: $domain" -ForegroundColor Cyan
    Write-Host ""
    Resolve-DnsName $domain -ErrorAction SilentlyContinue | Format-Table -AutoSize
}

function dns-reverse {
    param([string]$ip)
    
    if (-not $ip) {
        Write-Host "Usage: dns-reverse [ip]" -ForegroundColor Yellow
        return
    }
    
    Write-Host "🔍 Reverse DNS: $ip" -ForegroundColor Cyan
    Write-Host ""
    Resolve-DnsName $ip -ErrorAction SilentlyContinue | Format-Table -AutoSize
}

function dns-whois {
    param([string]$domain)
    
    if (-not $domain) {
        Write-Host "Usage: dns-whois [domain]" -ForegroundColor Yellow
        return
    }
    
    Write-Host "🔍 WHOIS: $domain" -ForegroundColor Cyan
    Write-Host ""
    
    if (Get-Command whois -ErrorAction SilentlyContinue) {
        whois $domain
    } else {
        Write-Host "❌ whois command non trouvé" -ForegroundColor Red
        Write-Host "Installation: choco install whois" -ForegroundColor Yellow
    }
}

# =========================
# 🌐 IP INFORMATION
# =========================

function myip {
    Write-Host "🌐 Votre IP publique:" -ForegroundColor Cyan
    
    try {
        $ip = (Invoke-WebRequest -Uri "ifconfig.me/ip" -UseBasicParsing -ErrorAction SilentlyContinue).Content.Trim()
        Write-Host "  IP: $ip" -ForegroundColor Green
    } catch {
        Write-Host "❌ Impossible de récupérer l'IP" -ForegroundColor Red
    }
}

function myip-full {
    Write-Host "🌐 Informations IP:" -ForegroundColor Cyan
    
    try {
        $json = Invoke-WebRequest -Uri "ipinfo.io" -UseBasicParsing | ConvertFrom-Json
        Write-Host "  IP: $($json.ip)" -ForegroundColor Green
        Write-Host "  Pays: $($json.country)" -ForegroundColor Green
        Write-Host "  Ville: $($json.city)" -ForegroundColor Green
        Write-Host "  ISP: $($json.org)" -ForegroundColor Green
    } catch {
        Write-Host "❌ Erreur: $_" -ForegroundColor Red
    }
}

function local-ip {
    Write-Host "🌐 IPs locales:" -ForegroundColor Cyan
    
    Get-NetIPAddress -AddressFamily IPv4 -AddressState 'Preferred' | ForEach-Object {
        Write-Host "  Interface: $($_.InterfaceAlias)" -ForegroundColor Green
        Write-Host "  IP: $($_.IPAddress)" -ForegroundColor White
    }
}

# =========================
# 🔐 CERTIFICATE INFO
# =========================

function cert-info {
    param([string]$hostname, [int]$port = 443)
    
    if (-not $hostname) {
        Write-Host "Usage: cert-info [hostname] [port]" -ForegroundColor Yellow
        return
    }
    
    Write-Host "🔐 Certificat SSL: ${hostname}:${port}" -ForegroundColor Cyan
    Write-Host ""
    
    try {
        $tcp = New-Object Net.Sockets.TcpClient
        $tcp.Connect($hostname, $port)
        $stream = $tcp.GetStream()
        $sslStream = New-Object System.Net.Security.SslStream($stream, $false)
        $sslStream.AuthenticateAsClient($hostname)
        
        $cert = $sslStream.RemoteCertificate
        Write-Host "Subject: $($cert.Subject)" -ForegroundColor Green
        Write-Host "Issuer: $($cert.Issuer)" -ForegroundColor Green
        Write-Host "Valid From: $($cert.GetEffectiveDateString())" -ForegroundColor Green
        Write-Host "Valid Until: $($cert.GetExpirationDateString())" -ForegroundColor Green
        
        $sslStream.Close()
        $tcp.Close()
    } catch {
        Write-Host "❌ Erreur: $_" -ForegroundColor Red
    }
}

# =========================
# 📊 NETWORK INFO
# =========================

function netstat-listening {
    Write-Host "📊 Ports en écoute:" -ForegroundColor Cyan
    Write-Host ""
    netstat -an | Select-String "LISTENING"
}

function tracert-host {
    param([string]$hostname)
    
    if (-not $hostname) {
        Write-Host "Usage: tracert-host [hostname]" -ForegroundColor Yellow
        return
    }
    
    Write-Host "🔍 Traceroute: $hostname" -ForegroundColor Cyan
    Write-Host ""
    tracert $hostname
}

function ping-host {
    param([string]$hostname, [int]$count = 4)
    
    if (-not $hostname) {
        Write-Host "Usage: ping-host [hostname] [count]" -ForegroundColor Yellow
        return
    }
    
    Write-Host "📡 Ping: $hostname ($count paquets)" -ForegroundColor Cyan
    Write-Host ""
    Test-NetConnection -ComputerName $hostname -TraceRoute $true -Hops $count
}

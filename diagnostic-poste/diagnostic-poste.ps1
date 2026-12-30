# Résume l'état d'un PC Windows. Lecture seule.
param([string]$Sortie, [switch]$Json)

function Get-Alertes($e) {
    foreach ($d in $e.Disques) {
        if ($d.Pourcent -lt 10) { "Disque $($d.Nom) presque plein ($($d.Pourcent) % libre)" }
    }
    if ($e.Jours -ge 14) { "PC allumé depuis $($e.Jours) jours, un redémarrage peut aider" }
    if ($e.RedemarrageRequis) { "Une mise à jour attend un redémarrage" }
    if ($e.MemoireLibre -lt 1) { "Moins de 1 Go de mémoire libre" }
    if (-not $e.Passerelle) { "Pas de passerelle : câble, Wi-Fi ou DHCP à vérifier" }
    elseif (-not $e.PasserelleRepond) { "La passerelle $($e.Passerelle) ne répond pas au ping" }
    if (-not $e.Dns) { "La résolution DNS ne marche pas" }
}

# Somme des fichiers des dossiers donnés, en octets. Un dossier absent compte pour 0.
function Get-Taille([string[]]$chemins) {
    [long](Get-ChildItem -LiteralPath $chemins -Recurse -Force -File -ErrorAction SilentlyContinue |
        Measure-Object Length -Sum).Sum
}

# Les 5 programmes qui prennent le plus de mémoire. Les processus de même nom sont additionnés.
function Get-Programmes($processus) {
    $processus | Group-Object Name | ForEach-Object {
        @{ Nom = $_.Name; Mo = [math]::Round(($_.Group | Measure-Object WorkingSet64 -Sum).Sum / 1MB) }
    } | Sort-Object { $_.Mo } -Descending | Select-Object -First 5
}

# Type de la carte qui mène à la passerelle, avec le signal en Wi-Fi.
# « netsh » : sortie de « netsh wlan show interfaces ».
function Get-Connexion($support, $netsh) {
    if ($support -eq '802.3') { 'câble' }
    elseif ($support -like '*802.11') {
        # shortcut: premier signal trouvé, à relier à la bonne carte si un PC a deux cartes Wi-Fi.
        if (($netsh -join "`n") -match '(?m)^\s*Signal\s*:\s*(\d+)\s*%') { "Wi-Fi, signal $($Matches[1]) %" }
        else { 'Wi-Fi, signal non lu' }
    }
    else { 'autre' }
}

# Windows utilise la route dont la somme des deux métriques est la plus petite.
function Get-Route($routes) {
    $routes | Sort-Object { $_.RouteMetric + $_.InterfaceMetric } | Select-Object -First 1
}

function Get-Etat {
    $os = Get-CimInstance Win32_OperatingSystem
    $route = Get-Route (Get-NetRoute -DestinationPrefix '0.0.0.0/0' -ErrorAction SilentlyContinue)
    $ip = if ($route) { $route.NextHop }
    $connexion = if ($route) {
        $carte = Get-NetAdapter -InterfaceIndex $route.InterfaceIndex -ErrorAction SilentlyContinue
        Get-Connexion $carte.PhysicalMediaType (netsh wlan show interfaces)
    }
    $disques = @(Get-CimInstance Win32_LogicalDisk -Filter 'DriveType=3' | Where-Object Size)
    # Windows sait où est Téléchargements, même si le dossier a été déplacé.
    $telechargements = (New-Object -ComObject Shell.Application).NameSpace('shell:Downloads').Self.Path
    # La corbeille est un dossier caché par disque, avec un sous-dossier par compte.
    $sid = [Security.Principal.WindowsIdentity]::GetCurrent().User.Value
    $corbeilles = $disques | ForEach-Object { $_.DeviceID + '\$Recycle.Bin\' + $sid }
    # Windows crée l'une de ces clés quand une mise à jour attend un redémarrage.
    $cles = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired',
        'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending'
    @{
        Poste            = $env:COMPUTERNAME
        Windows          = "$($os.Caption) ($($os.BuildNumber))"
        Jours            = ((Get-Date) - $os.LastBootUpTime).Days
        RedemarrageRequis = (Test-Path $cles) -contains $true
        MemoireLibre     = [math]::Round($os.FreePhysicalMemory / 1MB, 1)
        MemoireTotale    = [math]::Round($os.TotalVisibleMemorySize / 1MB, 1)
        Programmes       = @(Get-Programmes (Get-Process))
        Disques          = @($disques | ForEach-Object {
            @{ Nom = $_.DeviceID; Pourcent = [math]::Round(100 * $_.FreeSpace / $_.Size); LibreGo = [math]::Round($_.FreeSpace / 1GB) }
        })
        TelechargementsGo = [math]::Round((Get-Taille $telechargements) / 1GB, 1)
        CorbeilleGo      = [math]::Round((Get-Taille $corbeilles) / 1GB, 1)
        Connexion        = $connexion
        Passerelle       = $ip
        PasserelleRepond = [bool]($ip -and (Test-Connection $ip -Count 1 -Quiet))
        Dns              = [bool](Resolve-DnsName 'www.wikipedia.org' -QuickTimeout -ErrorAction SilentlyContinue)
    }
}

function Format-Rapport($e) {
    $reponse = @{ $true = 'répond'; $false = 'ne répond pas' }
    "Poste            : $($e.Poste)"
    "Windows          : $($e.Windows)"
    "Allumé depuis    : $($e.Jours) jour(s)"
    "Mémoire libre    : $($e.MemoireLibre) Go sur $($e.MemoireTotale) Go"
    'Les plus gourmands en mémoire :'
    foreach ($p in $e.Programmes) { "  $($p.Nom) : $($p.Mo) Mo" }
    foreach ($d in $e.Disques) { "Disque $($d.Nom)        : $($d.Pourcent) % libre ($($d.LibreGo) Go)" }
    "Téléchargements  : $($e.TelechargementsGo) Go"
    "Corbeille        : $($e.CorbeilleGo) Go"
    if ($e.Connexion) { "Connexion        : $($e.Connexion)" }
    if ($e.Passerelle) { "Passerelle       : $($e.Passerelle), $($reponse[$e.PasserelleRepond])" }
    else { "Passerelle       : aucune" }
    "DNS              : $($reponse[$e.Dns])"
    ''
    $alertes = @(Get-Alertes $e)
    if ($alertes) { 'À regarder :'; $alertes | ForEach-Object { "- $_" } }
    else { 'Rien à signaler.' }
}

# Les mêmes données, avec les alertes, pour être relues par un autre programme.
function Format-Json($e) {
    $e.Alertes = @(Get-Alertes $e)
    $e | ConvertTo-Json -Depth 3
}

# Chargé avec « . » (par test.ps1), le script définit les fonctions sans rien lancer.
if ($MyInvocation.InvocationName -ne '.') {
    $etat = Get-Etat
    $rapport = if ($Json) { Format-Json $etat } else { Format-Rapport $etat }
    $rapport
    if ($Sortie) { $rapport | Out-File $Sortie -Encoding utf8 }
}

. "$PSScriptRoot\diagnostic-poste.ps1"

function New-Etat { @{ Poste = 'TEST'; Windows = 'Windows'; Jours = 1; MemoireLibre = 4; MemoireTotale = 8
    Disques = @(@{ Nom = 'C:'; Pourcent = 50; LibreGo = 100 }); Passerelle = '192.168.1.1'; PasserelleRepond = $true; Dns = $true
    TelechargementsGo = 3.5; CorbeilleGo = 0
    Programmes = @(@{ Nom = 'navigateur'; Mo = 900 }) } }

$script:echecs = 0
function Test-Cas($nom, $changement, $attendu) {
    $e = New-Etat
    foreach ($cle in $changement.Keys) { $e[$cle] = $changement[$cle] }
    $texte = (Format-Rapport $e) -join "`n"
    if ($texte -like "*$attendu*") { "ok     $nom" } else { "ECHEC  $nom"; $script:echecs++ }
}

Test-Cas 'poste sain'          @{}                                                       'Rien à signaler.'
Test-Cas 'disque presque plein' @{ Disques = @(@{ Nom = 'C:'; Pourcent = 9; LibreGo = 5 }) } 'Disque C: presque plein (9 % libre)'
Test-Cas 'disque à 10 %'       @{ Disques = @(@{ Nom = 'C:'; Pourcent = 10; LibreGo = 5 }) } 'Rien à signaler.'
Test-Cas 'jamais redémarré'    @{ Jours = 14 }                                           'allumé depuis 14 jours'
Test-Cas 'mise à jour en attente' @{ RedemarrageRequis = $true }                        'attend un redémarrage'
Test-Cas 'peu de mémoire'      @{ MemoireLibre = 0.5 }                                   'Moins de 1 Go'
Test-Cas 'câble débranché'     @{ Passerelle = $null; PasserelleRepond = $false }        'Pas de passerelle'
Test-Cas 'DNS en panne'        @{ Dns = $false }                                         'La résolution DNS ne marche pas'
Test-Cas 'Téléchargements'     @{}                                                       'Téléchargements  : 3.5 Go'
Test-Cas 'corbeille vide'      @{}                                                       'Corbeille        : 0 Go'

Test-Cas 'programmes affichés'  @{}                                                      'navigateur : 900 Mo'

Test-Cas 'connexion affichée'   @{ Connexion = 'câble' }                                  'Connexion        : câble'

# Le JSON doit se relire, avec les alertes en liste même s'il n'y en a qu'une ou aucune.
$e = New-Etat
$sain = Format-Json $e | ConvertFrom-Json
$e.Dns = $false
$panne = Format-Json $e | ConvertFrom-Json
if ($sain.Alertes -is [array] -and $sain.Alertes.Count -eq 0 -and $panne.Alertes -is [array] -and
    $panne.Alertes[0] -eq 'La résolution DNS ne marche pas' -and $panne.Disques[0].Pourcent -eq 50) { 'ok     sortie JSON' }
else { 'ECHEC  sortie JSON'; $script:echecs++ }

# Sorties inventées, au format de « netsh wlan show interfaces ».
$netsh = '    Nom                    : Wi-Fi', '    Signal                 : 72%'
foreach ($cas in @(
        @('802.3', $netsh, 'câble'),
        @('Native 802.11', $netsh, 'Wi-Fi, signal 72 %'),
        @('Native 802.11', @(), 'Wi-Fi, signal non lu'),
        @('Unspecified', $netsh, 'autre'))) {
    $obtenu = Get-Connexion $cas[0] $cas[1]
    if ($obtenu -eq $cas[2]) { "ok     connexion $($cas[2])" } else { "ECHEC  connexion : $obtenu"; $script:echecs++ }
}

# Deux routes inventées, comme avec un câble et le Wi-Fi branchés en même temps.
$routes = [pscustomobject]@{ NextHop = 'wifi'; RouteMetric = 0; InterfaceMetric = 50 },
    [pscustomobject]@{ NextHop = 'cable'; RouteMetric = 0; InterfaceMetric = 25 }
if ((Get-Route $routes).NextHop -eq 'cable') { 'ok     route prioritaire' } else { 'ECHEC  route prioritaire'; $script:echecs++ }

# Six programmes inventés, dont un en deux processus : 5 gardés, le plus gros d'abord.
$processus = foreach ($p in ('a', 10), ('b', 60), ('c', 30), ('c', 40), ('d', 50), ('e', 20), ('f', 5)) {
    [pscustomobject]@{ Name = $p[0]; WorkingSet64 = $p[1] * 1MB }
}
$liste = (Get-Programmes $processus | ForEach-Object { "$($_.Nom)=$($_.Mo)" }) -join ' '
if ($liste -eq 'c=70 b=60 d=50 e=20 a=10') { 'ok     5 programmes les plus gourmands' } else { "ECHEC  programmes : $liste"; $script:echecs++ }

# Taille réelle : un dossier créé pour l'occasion, avec un sous-dossier et un dossier absent.
$dossier = Join-Path $env:TEMP "test-diagnostic-$PID"
New-Item -ItemType Directory "$dossier\sous dossier" -Force | Out-Null
[IO.File]::WriteAllBytes("$dossier\a.bin", (New-Object byte[] 1000))
[IO.File]::WriteAllBytes("$dossier\sous dossier\b.bin", (New-Object byte[] 24))
$taille = Get-Taille $dossier, "$dossier\absent"
if ($taille -eq 1024) { 'ok     taille d''un dossier' } else { "ECHEC  taille d'un dossier : $taille"; $script:echecs++ }
Remove-Item $dossier -Recurse

exit $script:echecs

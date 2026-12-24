. "$PSScriptRoot\diagnostic-poste.ps1"

function New-Etat { @{ Poste = 'TEST'; Windows = 'Windows'; Jours = 1; MemoireLibre = 4; MemoireTotale = 8
    Disques = @(@{ Nom = 'C:'; Pourcent = 50; LibreGo = 100 }); Passerelle = '192.168.1.1'; PasserelleRepond = $true; Dns = $true } }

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
Test-Cas 'peu de mémoire'      @{ MemoireLibre = 0.5 }                                   'Moins de 1 Go'
Test-Cas 'câble débranché'     @{ Passerelle = $null; PasserelleRepond = $false }        'Pas de passerelle'
Test-Cas 'DNS en panne'        @{ Dns = $false }                                         'La résolution DNS ne marche pas'

exit $script:echecs

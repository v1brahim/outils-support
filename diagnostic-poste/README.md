# diagnostic-poste

Quand un utilisateur dit « mon PC est lent », on lui pose toujours les mêmes questions : quel Windows, depuis quand il est allumé, combien de place sur le disque, qu'est-ce qui la prend, est-ce que le réseau marche. Ce script répond en une fois.

## Utilisation

```powershell
powershell -ExecutionPolicy Bypass -File diagnostic-poste.ps1
powershell -ExecutionPolicy Bypass -File diagnostic-poste.ps1 -Sortie rapport.txt
```

Il fonctionne sans droits administrateur et ne modifie rien.

## Exemple

Valeurs inventées pour l'exemple.

```
Poste            : PC-ACCUEIL
Windows          : Microsoft Windows 11 Professionnel (26100)
Allumé depuis    : 41 jour(s)
Mémoire libre    : 2.1 Go sur 8 Go
Disque C:        : 6 % libre (14 Go)
Téléchargements  : 12.4 Go
Corbeille        : 3.1 Go
Passerelle       : 192.168.1.1, répond
DNS              : répond

À regarder :
- Disque C: presque plein (6 % libre)
- PC allumé depuis 41 jours, un redémarrage peut aider
- Une mise à jour attend un redémarrage
```

## Limites

- Il regarde seulement les disques locaux.
- Le redémarrage en attente est lu dans deux clés du registre (Windows Update et composants Windows). Un logiciel qui demande un redémarrage d'une autre façon n'est pas signalé.
- Téléchargements et corbeille sont ceux du compte qui lance le script. Il faut le lancer depuis la session de l'utilisateur.
- Avec beaucoup de fichiers dans ces dossiers, le script met plus de temps.
- Une passerelle qui ne répond pas au ping n'est pas forcément en panne : certaines bloquent le ping.

## Test

```powershell
powershell -ExecutionPolicy Bypass -File test.ps1
```

# diagnostic-poste

Quand un utilisateur dit « mon PC est lent », on lui pose toujours les mêmes questions : quel Windows, depuis quand il est allumé, combien de place sur le disque, qu'est-ce qui la prend, quels programmes utilisent la mémoire, est-ce que le réseau marche. Ce script répond en une fois.

## Utilisation

```powershell
powershell -ExecutionPolicy Bypass -File diagnostic-poste.ps1
powershell -ExecutionPolicy Bypass -File diagnostic-poste.ps1 -Sortie rapport.txt
powershell -ExecutionPolicy Bypass -File diagnostic-poste.ps1 -Json -Sortie rapport.json
```

`-Json` donne les mêmes informations et la liste des alertes en JSON, pour les relire avec un autre programme.

Il fonctionne sans droits administrateur et ne modifie rien.

## Exemple

Valeurs inventées pour l'exemple.

```
Poste            : PC-ACCUEIL
Windows          : Microsoft Windows 11 Professionnel (26100)
Allumé depuis    : 41 jour(s)
Mémoire libre    : 2.1 Go sur 8 Go
Les plus gourmands en mémoire :
  chrome : 2350 Mo
  Teams : 780 Mo
  OUTLOOK : 420 Mo
  explorer : 210 Mo
  MsMpEng : 190 Mo
Disque C:        : 6 % libre (14 Go)
Téléchargements  : 12.4 Go
Corbeille        : 3.1 Go
Connexion        : Wi-Fi, signal 72 %
Passerelle       : 192.168.1.1, répond
DNS              : répond

À regarder :
- Disque C: presque plein (6 % libre)
- PC allumé depuis 41 jours, un redémarrage peut aider
- Une mise à jour attend un redémarrage
```

## Limites

- Il regarde seulement les disques locaux.
- La mémoire par programme est une estimation : la mémoire partagée entre plusieurs processus est comptée plusieurs fois.
- Le rapport contient le nom du poste, l'adresse de la passerelle et des noms de programmes. Ne pas le publier, et le relire avant de le joindre à un ticket.
- Le redémarrage en attente est lu dans deux clés du registre (Windows Update et composants Windows). Un logiciel qui demande un redémarrage d'une autre façon n'est pas signalé.
- Téléchargements et corbeille sont ceux du compte qui lance le script. Il faut le lancer depuis la session de l'utilisateur.
- Avec beaucoup de fichiers dans ces dossiers, le script met plus de temps.
- La connexion affichée est celle de la route par défaut que Windows utilise en premier. Avec un VPN, elle peut s'afficher « autre ».
- Le signal Wi-Fi vient de `netsh`. Sur les Windows 11 récents, il faut que la localisation soit activée, sinon le script affiche « signal non lu ».
- Une passerelle qui ne répond pas au ping n'est pas forcément en panne : certaines bloquent le ping.

## Test

```powershell
powershell -ExecutionPolicy Bypass -File test.ps1
```

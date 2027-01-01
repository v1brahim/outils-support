# verif-sites

Un certificat expiré bloque les visiteurs d'un site avec un message d'alerte. Ce script dit jusqu'à quelle date le certificat d'un site est valable, pour le renouveler à temps.

## Utilisation

Il faut Python 3, sans module à installer.

```powershell
python verif_sites.py example.com
```

Donner seulement le nom du site, sans `https://`.

Pour vérifier plusieurs sites, les écrire dans un fichier texte (UTF-8), un par ligne. Les lignes vides et celles qui commencent par `#` sont ignorées.

```
# sites à surveiller
example.com
example.org
```

```powershell
python verif_sites.py -f sites.txt
```

Le code de sortie vaut 0 si tous les certificats sont acceptés, 1 si au moins un site échoue, 2 si la commande ou le fichier est incorrect.

## Exemple

Valeurs inventées pour l'exemple.

```
intranet.example : certificat valable jusqu'au 15/03/2027, encore 73 jour(s)
```

## Limites

- Les sites sont vérifiés l'un après l'autre, sur le port 443. Un site qui ne répond pas peut bloquer environ 10 secondes ou plus.
- Si le certificat est refusé (expiré, mauvais nom, autorité inconnue), le script donne la raison en anglais, sans la date.
- La vérification utilise les autorités reconnues par le poste qui lance le script. Derrière un proxy qui inspecte le HTTPS, il lit le certificat du proxy.

## Test

Le test ne se connecte à aucun site.

```powershell
python test_verif_sites.py
```

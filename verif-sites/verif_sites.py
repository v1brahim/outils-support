import socket
import ssl
import sys
from datetime import datetime, timezone


def jours_restants(date_certificat, maintenant):
    secondes = ssl.cert_time_to_seconds(date_certificat)
    fin = datetime.fromtimestamp(secondes, timezone.utc)
    return fin, (fin - maintenant).days


def lire_expiration(site):
    contexte = ssl.create_default_context()
    with socket.create_connection((site, 443), timeout=10) as connexion:
        with contexte.wrap_socket(connexion, server_hostname=site) as tls:
            return tls.getpeercert()["notAfter"]


def lire_liste(chemin):
    # utf-8-sig : le Bloc-notes et PowerShell ajoutent parfois un BOM au début
    with open(chemin, encoding="utf-8-sig") as fichier:
        lignes = [ligne.strip() for ligne in fichier]
    return [ligne for ligne in lignes if ligne and not ligne.startswith("#")]


def verifier(site):
    try:
        date_certificat = lire_expiration(site)
    except ssl.SSLCertVerificationError as erreur:
        print(f"{site} : certificat refusé ({erreur.verify_message})")
        return 1
    except (OSError, UnicodeError) as erreur:
        print(f"{site} : connexion impossible ({erreur})")
        return 1
    fin, jours = jours_restants(date_certificat, datetime.now(timezone.utc))
    print(f"{site} : certificat valable jusqu'au {fin:%d/%m/%Y}, encore {jours} jour(s)")
    return 0


def main(arguments):
    if len(arguments) == 1:
        sites = arguments
    elif len(arguments) == 2 and arguments[0] == "-f":
        try:
            sites = lire_liste(arguments[1])
        except (OSError, UnicodeError) as erreur:
            print(f"{arguments[1]} : fichier illisible ({erreur})")
            return 2
    else:
        print("Usage : python verif_sites.py nom-du-site")
        print("        python verif_sites.py -f sites.txt")
        return 2
    # liste et non générateur : tous les sites sont vérifiés, même après un échec
    return max([verifier(site) for site in sites], default=0)


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))

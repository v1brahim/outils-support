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


def main(arguments):
    if len(arguments) != 1:
        print("Usage : python verif_sites.py nom-du-site")
        return 2
    site = arguments[0]
    try:
        date_certificat = lire_expiration(site)
    except ssl.SSLCertVerificationError as erreur:
        print(f"{site} : certificat refusé ({erreur.verify_message})")
        return 1
    except OSError as erreur:
        print(f"{site} : connexion impossible ({erreur})")
        return 1
    fin, jours = jours_restants(date_certificat, datetime.now(timezone.utc))
    print(f"{site} : certificat valable jusqu'au {fin:%d/%m/%Y}, encore {jours} jour(s)")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))

import os
import tempfile
import unittest
from datetime import datetime, timezone

from verif_sites import jours_restants, lire_liste, main


class TestVerifSites(unittest.TestCase):
    def test_jours_restants(self):
        maintenant = datetime(2027, 1, 1, tzinfo=timezone.utc)
        fin, jours = jours_restants("Jan 31 12:00:00 2027 GMT", maintenant)
        self.assertEqual((fin.day, fin.month, fin.year), (31, 1, 2027))
        self.assertEqual(jours, 30)

    def test_sans_nom_de_site(self):
        self.assertEqual(main([]), 2)

    def test_lire_liste(self):
        with tempfile.TemporaryDirectory() as dossier:
            chemin = os.path.join(dossier, "sites.txt")
            with open(chemin, "w", encoding="utf-8-sig") as fichier:
                fichier.write("# sites du client\nexample.com\n\n  example.org  \n")
            self.assertEqual(lire_liste(chemin), ["example.com", "example.org"])

    def test_fichier_absent(self):
        self.assertEqual(main(["-f", "absent.txt"]), 2)


if __name__ == "__main__":
    unittest.main()

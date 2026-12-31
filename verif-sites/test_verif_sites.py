import unittest
from datetime import datetime, timezone

from verif_sites import jours_restants, main


class TestVerifSites(unittest.TestCase):
    def test_jours_restants(self):
        maintenant = datetime(2027, 1, 1, tzinfo=timezone.utc)
        fin, jours = jours_restants("Jan 31 12:00:00 2027 GMT", maintenant)
        self.assertEqual((fin.day, fin.month, fin.year), (31, 1, 2027))
        self.assertEqual(jours, 30)

    def test_sans_nom_de_site(self):
        self.assertEqual(main([]), 2)


if __name__ == "__main__":
    unittest.main()

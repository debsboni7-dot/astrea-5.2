import unittest
from pathlib import Path
from PIL import Image
import hashlib
import json

ROOT = Path(__file__).resolve().parents[1]

class TerrainTextureTests(unittest.TestCase):
    def test_terrain_pngs_exist_and_are_512_square(self):
        names = ("grass_main.png", "grass_varied.png", "dirt_path.png", "water_river.png", "pebbles_bank.png")
        for name in names:
            with self.subTest(name=name):
                path = ROOT / "assets/textures/terrain" / name
                self.assertTrue(path.is_file(), path)
                with Image.open(path) as image:
                    self.assertEqual(image.size, (512, 512))

    def test_registries_identical_and_glb_limit_unchanged(self):
        primary = (ROOT / "ASSET_REGISTRY.json").read_bytes()
        mirror = (ROOT / "assets/registry.json").read_bytes()
        self.assertEqual(primary, mirror)
        import json
        doc = json.loads(primary)
        self.assertEqual(len(doc["assets"]), 11)
        self.assertEqual(doc["glb_limit"], 15)
        records = doc["terrain_textures"]
        self.assertEqual(len(records), 5)
        for record in records:
            with self.subTest(texture=record["id"]):
                path = ROOT / record["path"]
                data = path.read_bytes()
                self.assertEqual(record["size_bytes"], len(data))
                self.assertEqual(record["sha256"], hashlib.sha256(data).hexdigest())
        dirt = next(item for item in records if item["id"] == "dirt_path")
        self.assertEqual(dirt["source_tile"], "sheet03_21.png")

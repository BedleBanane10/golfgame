import json
import unittest
from pathlib import Path
from tools.validate_content import validate_chain


class ChainValidation(unittest.TestCase):
    def test_rejected(self):
        for path, value in [
            (("balls","bank","on"),"energy"),
            (("balls","stop","start"),"missing"),
            (("skills","boost","cost"),-1),
            (("skills","brake","limit"),999),
            (("stats","capacity","base"),99),
            (("items","regen","mods","unknown"),1),
            (("skills","boost","values"),[2,1,0]),
            (("items","regen","on"),"energy"),
            (("items","wave","op"),"eval"),
            (("courses",0,"objects",1,0),"nord"),
            (("courses",0,"objects",2,5),"missing"),
        ]:
            with self.subTest(path=path):
                data = json.loads(Path("content/chain.json").read_text())
                obj = data
                for part in path[:-1]:
                    obj = obj[part]
                obj[path[-1]] = value
                with self.assertRaises(ValueError):
                    validate_chain(data)

import unittest
from select_simulator import select_device

class DeviceTests(unittest.TestCase):
    def setUp(self):
        self.payload = {"devices":{
            "com.apple.CoreSimulator.SimRuntime.iOS-18-2":[{"name":"iPhone 16","udid":"old","isAvailable":True}],
            "com.apple.CoreSimulator.SimRuntime.iOS-26-0":[{"name":"iPhone 17 Pro","udid":"phone","isAvailable":True},{"name":"iPad Pro","udid":"pad","isAvailable":True},{"name":"iPhone Z","udid":"not-available","isAvailable":False}],
            "com.apple.CoreSimulator.SimRuntime.tvOS-26-0":[{"name":"iPhone unexpected","udid":"tv","isAvailable":True}]
        }}
    def test_phone_uses_latest_available_ios(self): self.assertEqual(select_device(self.payload,"iPhone"),"phone")
    def test_pad(self): self.assertEqual(select_device(self.payload,"iPad"),"pad")
    def test_absence_fails(self):
        with self.assertRaisesRegex(ValueError,"No available"):
            select_device({"devices":{}},"iPhone")
    def test_unknown_type_fails(self):
        with self.assertRaises(ValueError): select_device(self.payload,"Mac")

if __name__ == "__main__": unittest.main()

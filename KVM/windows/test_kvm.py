import unittest
from unittest.mock import patch
import kvm

class SwitchTest(unittest.TestCase):
    @patch.object(kvm, 'wake_mac')
    def test_routes(self, wake_mac):
        for handles, source, expected in [([1],15,1),([1],19,0),([1],17,0),([1,2],15,0),([],15,0)]:
            with self.subTest(handles=handles, source=source), patch.object(kvm,'monitors',return_value=handles), patch.object(kvm,'model',return_value=True), patch.object(kvm,'read',side_effect=[source,19]), patch.object(kvm.dx,'SetVCPFeature',return_value=True) as send, patch.object(kvm.dx,'DestroyPhysicalMonitor') as close, patch.object(kvm.time,'sleep'):
                if len(handles)==1:
                    kvm.switch()
                else:
                    with self.assertRaises(RuntimeError):
                        kvm.switch()
                self.assertEqual(send.call_count,expected)
                if expected:
                    send.assert_called_once_with(1,96,19)
                self.assertEqual(close.call_count,len(handles))

if __name__ == '__main__':
    unittest.main()

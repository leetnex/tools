import ctypes as c
from ctypes import wintypes as w
dx=c.WinDLL('dxva2',use_last_error=True)
user=c.windll.user32
class Physical(c.Structure):
    _fields_=[('handle',w.HANDLE),('name',w.WCHAR*128)]
def monitors():
    result=[]
    @c.WINFUNCTYPE(w.BOOL,w.HANDLE,w.HDC,c.c_void_p,w.LPARAM)
    def visit(h,*args):
        count=w.DWORD()
        if dx.GetNumberOfPhysicalMonitorsFromHMONITOR(w.HANDLE(h),c.byref(count)):
            arr=(Physical*count.value)()
            if dx.GetPhysicalMonitorsFromHMONITOR(w.HANDLE(h),count,arr):
                result.extend(w.HANDLE(m.handle) for m in arr)
        return True
    user.EnumDisplayMonitors(None,None,visit,0)
    return result
def read(h,v=0x60):
    val=w.DWORD()
    if not dx.GetVCPFeatureAndVCPFeatureReply(h,v,None,c.byref(val),None):
        raise c.WinError(c.get_last_error())
    return val.value

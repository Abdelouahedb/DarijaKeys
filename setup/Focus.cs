using System.Windows.Automation;
using System.Windows.Forms;
using System.Drawing;
using System.Text;using System;using System.Runtime.InteropServices;
[ComImport,InterfaceType(ComInterfaceType.InterfaceIsIUnknown),Guid("71c6e74c-0f28-11d8-a82a-00065b84435c")] interface Manager{[PreserveSig] int Activate(uint type,ushort lang,ref Guid cls,ref Guid profile,IntPtr layout,uint flags);}
public class SelectDarija{ public static int Run(){var m=(Manager)Activator.CreateInstance(Type.GetTypeFromCLSID(new Guid("33c53a50-f456-4884-b049-85fd643ecfed")));var c=new Guid("CF269AD1-1E2E-45E0-92A2-83FED833D8BF");var p=new Guid("AC78D5E9-54D3-4F08-9C15-0B38D0820A87");return m.Activate(1,6145,ref c,ref p,IntPtr.Zero,0x20000000);}}
class FocusKeeper{
 [DllImport("user32.dll")] static extern IntPtr GetForegroundWindow();
 [DllImport("user32.dll")] static extern IntPtr FindWindow(string c,string t);
 [DllImport("user32.dll")] static extern int GetClassName(IntPtr h,StringBuilder s,int n);
 static AutomationElement indicator;
 static IntPtr last;
 static bool darija,enabled=true;
 static DateTime changed,wait,scan;
 static string Read(){
 if(indicator!=null){
 string name=indicator.Current.Name;
 if(name.Contains("DarijaKeys")||name.Contains("Kanmli Darija")||name.Contains("To switch input methods"))return name;
 indicator=null;}
 if(DateTime.UtcNow<scan)return "";
 scan=DateTime.UtcNow.AddSeconds(2);
 var root=AutomationElement.FromHandle(FindWindow("Shell_TrayWnd",null));
 foreach(AutomationElement e in root.FindAll(TreeScope.Descendants,new PropertyCondition(AutomationElement.AutomationIdProperty,"SystemTrayIcon"))){
 var n=e.Current.Name;
 if(n.Contains("DarijaKeys")||n.Contains("Kanmli Darija")||n.Contains("To switch input methods")){indicator=e;return n;}}
 return "";
 }
 static void Tick(object sender,EventArgs args){
 try{
 var now=DateTime.UtcNow;
 if(!enabled||now<wait)return;
 var h=GetForegroundWindow();if(h==IntPtr.Zero)return;
 var cls=new StringBuilder(128);GetClassName(h,cls,128);
 if(h!=last){last=h;changed=now;return;}
 if((now-changed).TotalMilliseconds<180)return;
 var n=Read();if(n.Length==0||h!=GetForegroundWindow())return;
 bool active=n.Contains("DarijaKeys")||n.Contains("Kanmli Darija");
 if(darija&&!active&&(now-changed).TotalMilliseconds<700 && !cls.ToString().Contains("Switcher") && !cls.ToString().Contains("CoreWindow")){
 changed=DateTime.MinValue;
 SelectDarija.Run();wait=now.AddMilliseconds(550);return;}
 darija=active;changed=DateTime.MinValue;
 }catch{indicator=null;darija=false;}
 }
 [STAThread] static void Main(){
 bool first;using(var mutex=new System.Threading.Mutex(true,"Local\\DarijaKeysFocus1",out first)){
 if(!first)return;
 using(var tray=new NotifyIcon()){tray.Icon=Icon.ExtractAssociatedIcon(Application.ExecutablePath);tray.Text="DarijaKeys focus helper";var m=new ContextMenuStrip();
 var toggle=m.Items.Add("Pause");toggle.Click+=delegate{enabled=!enabled;darija=false;toggle.Text=enabled?"Pause":"Resume";};
 m.Items.Add("Exit",null,delegate{Application.Exit();});tray.ContextMenuStrip=m;tray.Visible=true;
 var timer=new Timer(); timer.Interval=220; timer.Tick+=Tick;timer.Start();Application.Run();tray.Visible=false;}
 }}
}


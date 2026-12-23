using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Drawing;
using System.IO;
using System.Reflection;
using System.Runtime.InteropServices;
using System.Text;
using System.Threading;
using System.Windows.Forms;

[assembly: AssemblyTitle("DarijaKeys focus helper")]
[assembly: AssemblyProduct("DarijaKeys")]
[assembly: AssemblyVersion("0.2.2.0")]

[ComImport, InterfaceType(ComInterfaceType.InterfaceIsIUnknown), Guid("71c6e74c-0f28-11d8-a82a-00065b84435c")]
interface ITfInputProcessorProfileMgr {
    [PreserveSig] int ActivateProfile(uint type, ushort lang, ref Guid clsid, ref Guid profile, IntPtr hkl, uint flags);
}

/// Keeps DarijaKeys selected when another app comes to the front. It reads which window is in front and
/// its input language; it never sees keys, text or window titles.
class FocusKeeper {
    delegate void WinEvent(IntPtr hook, uint ev, IntPtr hwnd, int obj, int child, uint thread, uint time);
    [StructLayout(LayoutKind.Sequential)] struct Rect { public int L, T, R, B; }
    [StructLayout(LayoutKind.Sequential)] struct GuiInfo {
        public int size, flags; public IntPtr active, focus, capture, menu, move, caret; public Rect rc;
    }
    [DllImport("user32.dll")] static extern IntPtr GetForegroundWindow();
    [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
    [DllImport("user32.dll")] static extern IntPtr GetKeyboardLayout(uint thread);
    [DllImport("user32.dll")] static extern bool GetGUIThreadInfo(uint thread, ref GuiInfo info);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int GetClassName(IntPtr h, StringBuilder s, int n);
    [DllImport("user32.dll")] static extern IntPtr SetWinEventHook(uint min, uint max, IntPtr mod, WinEvent f, uint pid, uint tid, uint flags);
    [DllImport("user32.dll")] static extern bool UnhookWinEvent(IntPtr hook);

    static readonly Keeper keeper = new Keeper();
    static readonly Stopwatch clock = Stopwatch.StartNew();
    static bool enabled = true;
    static string trace, lastTrace;

    /// The taskbar, its flyouts and Alt+Tab: they take the focus for a moment, nobody types there.
    static bool IsShell(IntPtr h, uint pid) {
        var cls = new StringBuilder(128);
        GetClassName(h, cls, 128);
        string c = cls.ToString();
        if (c == "CabinetWClass" || c == "ExploreWClass") return false; // File Explorer
        return ProcessIs(pid, "explorer", "ShellExperienceHost", "ShellHost", "StartMenuExperienceHost", "TextInputHost");
    }

    static uint namedPid;
    static string name = "";
    static bool ProcessIs(uint pid, params string[] names) {
        if (pid != namedPid) {
            try { using (var p = Process.GetProcessById((int)pid)) name = p.ProcessName; }
            catch (Exception) { name = ""; }
            namedPid = pid;
        }
        return Array.Exists(names, n => n.Equals(name, StringComparison.OrdinalIgnoreCase));
    }

    static void Check() {
        if (!enabled) return;
        IntPtr front = GetForegroundWindow();
        if (front == IntPtr.Zero) return;
        // A Store app's frame belongs to another process than the field being typed in.
        var info = new GuiInfo();
        info.size = Marshal.SizeOf(typeof(GuiInfo));
        IntPtr field = GetGUIThreadInfo(0, ref info) && info.focus != IntPtr.Zero ? info.focus : front;
        uint pid, fieldPid;
        GetWindowThreadProcessId(front, out pid);
        uint thread = GetWindowThreadProcessId(field, out fieldPid);
        int lang = (int)(GetKeyboardLayout(thread).ToInt64() & 0xFFFF);
        bool shell = IsShell(front, pid);
        bool act = keeper.Step(clock.ElapsedMilliseconds, (front.ToInt64() << 24) ^ thread, shell, lang);
        if (trace != null) Trace(front, shell, lang, act);
        if (act && Select() < 0) keeper.GiveUp();
    }

    /// DarijaKeys for the whole session: what choosing it in Win+Space does.
    static int Select() {
        object o = Activator.CreateInstance(Type.GetTypeFromCLSID(new Guid("33c53a50-f456-4884-b049-85fd643ecfed")));
        try {
            var clsid = new Guid("EA51B122-1E2E-45E0-92A2-83FED833D8BF");
            var profile = new Guid("C52B8A22-54D3-4F08-9C15-0B38D0820A87");
            return ((ITfInputProcessorProfileMgr)o).ActivateProfile(1, Keeper.Darija, ref clsid, ref profile, IntPtr.Zero, 0x20000000);
        } finally { Marshal.ReleaseComObject(o); }
    }

    /// `--trace file`: window class and language only, for bug reports.
    static void Trace(IntPtr h, bool shell, int lang, bool act) {
        var cls = new StringBuilder(128);
        GetClassName(h, cls, 128);
        string s = name + "/" + cls + (shell ? " shell" : "") + " lang=" + lang.ToString("X4") + " wanted=" + keeper.Wanted + (act ? " SELECT" : "");
        if (s == lastTrace) return;
        lastTrace = s;
        File.AppendAllText(trace, clock.ElapsedMilliseconds + " " + s + Environment.NewLine);
    }

    static void Safe(Action f) { try { f(); } catch (Exception) { /* a window closed under us: next tick */ } }

    [STAThread] static void Main(string[] args) {
        if (args.Length == 2 && args[0] == "--trace") trace = args[1];
        if (args.Length == 1 && args[0] == "--activate") {
            try { Environment.ExitCode = Select() < 0 ? 1 : 0; }
            catch (COMException) { Environment.ExitCode = 1; }
            return;
        }
        bool first;
        using (var mutex = new Mutex(true, "Local\\DarijaKeysFocus1", out first))
        using (var quit = new EventWaitHandle(false, EventResetMode.ManualReset, "Local\\DarijaKeysFocusExit")) {
            // `--exit`: ask the running helper to close (installer, uninstaller).
            if (args.Length == 1 && args[0] == "--exit") { if (!first) quit.Set(); return; }
            if (!first) return;
            quit.Reset();
            using (var tray = new NotifyIcon())
            using (var timer = new System.Windows.Forms.Timer()) {
                tray.Icon = Icon.ExtractAssociatedIcon(Application.ExecutablePath);
                tray.Text = "DarijaKeys: keeps Darija on across apps";
                var menu = new ContextMenuStrip();
                var toggle = menu.Items.Add("Pause");
                toggle.Click += delegate {
                    enabled = !enabled;
                    keeper.Reset();
                    toggle.Text = enabled ? "Pause" : "Resume";
                    tray.Text = enabled ? "DarijaKeys: keeps Darija on across apps" : "DarijaKeys: paused";
                };
                menu.Items.Add("Exit", null, delegate { Application.Exit(); });
                tray.ContextMenuStrip = menu;
                tray.Visible = true;
                // The hook reacts to a switch at once; the timer notices Win+Space and confirms.
                WinEvent onFront = delegate { Safe(Check); };
                IntPtr hook = SetWinEventHook(3, 3, IntPtr.Zero, onFront, 0, 0, 0);
                timer.Interval = 150;
                timer.Tick += delegate { if (quit.WaitOne(0)) Application.Exit(); else Safe(Check); };
                timer.Start();
                Application.Run();
                UnhookWinEvent(hook);
                GC.KeepAlive(onFront);
                tray.Visible = false;
            }
        }
    }
}

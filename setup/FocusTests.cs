using System;

/// Tests of Keeper: compiled and run by Package.ps1.
class FocusTests {
    const int D = Keeper.Darija, EN = 0x0409, FR = 0x040C;
    static int failed;
    static void Check(string name, bool ok) {
        Console.WriteLine((ok ? "ok    " : "FAIL  ") + name);
        if (!ok) failed++;
    }
    static Keeper Writing(long win) { var k = new Keeper(); k.Step(0, win, false, D); return k; }
    /// Runs 10 steps of 100 ms and counts the selections.
    static int Run(Keeper k, long from, long win, int lang) {
        int n = 0;
        for (int i = 0; i < 30; i++) if (k.Step(from + i * 100, win, false, lang)) n++;
        return n;
    }
    static int Main() {
        var k = Writing(1);
        Check("new window in English is restored", !k.Step(5000, 2, false, EN) && k.Step(5100, 2, false, EN));
        Check("stops once restored", !k.Step(5200, 2, false, D) && !k.Step(9000, 2, false, D) && k.Wanted);

        k = Writing(1);
        k.Step(5000, 1, false, EN);
        Check("Win+Space to English is respected", !k.Wanted && Run(k, 6000, 2, EN) == 0);

        k = Writing(1); k.Step(5000, 0, true, EN); k.Step(5100, 9, true, EN); k.Step(5500, 1, false, EN);
        Check("a choice in the taskbar flyout is respected", !k.Wanted && Run(k, 6000, 1, EN) == 0);

        k = Writing(1); k.Step(5000, 9, true, EN);
        Check("another app through the taskbar is restored", Run(k, 5100, 2, EN) > 0);

        k = Writing(1);
        Check("gives up on a window that refuses", Run(k, 5000, 2, EN) == 3 && k.Wanted);
        Check("and still restores in the next one", Run(k, 9000, 3, EN) == 3);

        k = Writing(1); k.Step(5000, 2, false, D);
        Check("a late reset by the app is undone", k.Step(5300, 2, false, EN));

        k = new Keeper(); k.Step(0, 1, false, EN);
        Check("English users are left alone", Run(k, 1000, 2, FR) == 0 && Run(k, 5000, 3, EN) == 0);
        k.Step(9000, 3, false, D);
        Check("choosing Darija arms it", k.Wanted && Run(k, 9100, 4, EN) == 3);

        k = Writing(1);
        k.Step(5000, 2, false, EN); k.Step(5050, 2, false, FR);
        Check("another language picked while restoring wins", !k.Wanted && Run(k, 5100, 2, FR) == 0);

        k = Writing(1);
        Check("unknown language is ignored", !k.Step(5000, 2, false, 0) && k.Wanted);
        return failed;
    }
}

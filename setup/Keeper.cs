using System;

/// Decides when Darija must be selected again. Pure logic, no Windows calls (see FocusTests.cs).
///
/// Windows may give an app its default language when it comes to the front. Whoever was typing Darija
/// expects Darija there too, but a language the user picks must win. So:
/// - the language changes while one window stays in front: the user did it, follow it;
/// - another window comes to the front with another language: put Darija back, a few tries at most;
/// - the same window comes back after a taskbar or flyout visit with another language: the user picked
///   it there, follow it.
public class Keeper {
    public const int Darija = 0x1801; // ar-MA, the language DarijaKeys registers under
    const long Settle = 80, Retry = 350, Late = 700;
    const int Tries = 3;

    long window, entered, next;
    int seen, tries;
    bool known, inShell, pending;

    /// The user is writing Darija.
    public bool Wanted { get; private set; }

    /// Forget everything: the next window is taken as it is.
    public void Reset() { known = inShell = pending = Wanted = false; window = 0; }

    /// The keyboard cannot be selected (not installed or disabled for this account).
    public void GiveUp() { pending = Wanted = false; }

    /// `win` identifies the window being typed in, `shell` marks the taskbar and its flyouts, `lang` is
    /// the input language of the window's thread (0 = unknown). True: select Darija now.
    public bool Step(long now, long win, bool shell, int lang) {
        if (win == 0 || lang == 0) return false;
        if (shell) { inShell = true; return false; }
        if (!known) {
            known = true; window = win; seen = lang; inShell = false; entered = now;
            Wanted = lang == Darija;
            return false;
        }
        if (win != window) {
            window = win; seen = lang; inShell = false; entered = now; tries = 0;
            if (lang == Darija) Wanted = true;
            pending = Wanted && lang != Darija;
            next = now + Settle;
            return false;
        }
        if (inShell) {
            inShell = false;
            if (lang != seen) { seen = lang; Wanted = lang == Darija; pending = false; }
            return false;
        }
        if (lang != seen) {
            seen = lang;
            if (lang == Darija) { Wanted = true; pending = false; }
            else if (Wanted && !pending && now - entered < Late && tries < Tries) { pending = true; next = now; }
            else { Wanted = false; pending = false; }
        }
        if (!pending || now < next) return false;
        if (tries == Tries) { pending = false; return false; } // e.g. a window run as administrator
        tries++;
        next = now + Retry;
        return true;
    }
}

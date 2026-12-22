//! The shipped Darija word list (`data/seed/darija-words.tsv`): everyday words and names that come first
//! when their spelling is typed. It is the lowest learned layer (`user::Layered`): whatever the person
//! picks, corrects or rejects wins over it. Kept in memory only, never written to the user's journal.

use crate::normalize::LatinBuffer;
use crate::user::MemoryUser;

const BUILTIN: &str = include_str!("../../../data/seed/darija-words.tsv");

/// `(typed spelling, engine key, Arabic)` rows of a word list; `Err` names the first bad line.
pub fn parse(text: &str) -> Result<Vec<(String, String, String)>, String> {
    let mut rows: Vec<(String, String, String)> = Vec::new();
    let mut seen = std::collections::HashSet::new();
    let mut header = false;
    for (i, line) in text.lines().enumerate() {
        let line = line.trim_end_matches('\r');
        if line.trim().is_empty() || line.starts_with('#') {
            continue;
        }
        if !header {
            header = true;
            continue;
        }
        let bad = |why: &str| Err(format!("line {}: {why}: {line}", i + 1));
        let f: Vec<&str> = line.split('\t').collect();
        let [latin, arabic, kind, dialects] = f[..] else {
            return bad("4 columns expected");
        };
        let mut buf = LatinBuffer::new();
        buf.set(latin);
        let key = buf.key();
        // The journal's limits: a person may pick a listed word later, and that must fit a record.
        if buf.raw() != latin || key.is_empty() || key.len() > 32 || arabic.len() > 84 {
            return bad("not one typed word");
        }
        let letter = |c: char| ('\u{0621}'..='\u{0652}').contains(&c) || ('\u{0670}'..='\u{077F}').contains(&c);
        if arabic.split(' ').count() > 3
            || arabic.split(' ').any(|w| w.is_empty() || !w.chars().all(letter))
        {
            return bad("Arabic script only, up to three words");
        }
        if !matches!(kind, "word" | "name") || !matches!(dialects, "MAG" | "all") {
            return bad("unknown kind or dialect");
        }
        if !seen.insert(key.clone()) {
            return bad("spelling listed twice");
        }
        rows.push((latin.to_string(), key, arabic.to_string()));
    }
    Ok(rows)
}

/// The built-in list as a learned layer (`UserStore::set_defaults`).
pub fn builtin() -> MemoryUser {
    let mut user = MemoryUser::new();
    for (_, key, arabic) in parse(BUILTIN).unwrap_or_default() {
        user.record(&key, &arabic, 0, false, None);
    }
    user
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::user::UserScorer;

    #[test]
    fn the_shipped_list_is_valid() {
        let rows = parse(BUILTIN).unwrap();
        assert!(rows.len() > 300, "{}", rows.len());
        let words = builtin();
        assert_eq!(words.sticky("howa").as_deref(), Some("هو"));
        assert_eq!(words.sticky("casa").as_deref(), Some("كازا"));
    }

    #[test]
    fn mistakes_are_reported_with_their_line() {
        let h = "latin\tarabic\tkind\tdialects\n";
        assert!(parse(&format!("{h}a b\tاب\tword\tMAG\n")).is_err());
        assert!(parse(&format!("{h}ab\tabc\tword\tMAG\n")).is_err());
        assert!(parse(&format!("{h}ab\tاب\tword\tMAG\nab\tعب\tword\tMAG\n"))
            .unwrap_err()
            .starts_with("line 3"));
    }
}

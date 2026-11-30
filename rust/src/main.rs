use std::collections::BTreeMap;
use std::env;
use std::fs;
use std::io::{self, Read, Write};
use std::process::ExitCode;

// Independent Rust implementation of the poly-wordfreq specification.
fn count_tokens(text: &str) -> BTreeMap<String, usize> {
    let mut counts = BTreeMap::new();
    let mut current = String::new();
    for byte in text.bytes() {
        if byte.is_ascii_alphanumeric() {
            current.push((byte as char).to_ascii_lowercase());
        } else if !current.is_empty() {
            *counts.entry(std::mem::take(&mut current)).or_insert(0) += 1;
        }
    }
    if !current.is_empty() {
        *counts.entry(current).or_insert(0) += 1;
    }
    counts
}

fn ranked(counts: &BTreeMap<String, usize>, top: usize) -> Vec<(&String, &usize)> {
    let mut items: Vec<_> = counts.iter().collect();
    items.sort_by(|a, b| b.1.cmp(a.1).then_with(|| a.0.cmp(b.0)));
    if top > 0 {
        items.truncate(top);
    }
    items
}

fn format_text(counts: &BTreeMap<String, usize>, top: usize) -> String {
    let mut out = String::new();
    for (word, count) in ranked(counts, top) {
        out.push_str(word);
        out.push('\t');
        out.push_str(&count.to_string());
        out.push('\n');
    }
    out
}

fn format_json(counts: &BTreeMap<String, usize>, top: usize) -> String {
    // Tokens are ASCII alphanumeric only, so no JSON escaping is needed.
    let mut out = String::from("[");
    for (index, (word, count)) in ranked(counts, top).iter().enumerate() {
        if index > 0 {
            out.push(',');
        }
        out.push_str("[\"");
        out.push_str(word);
        out.push_str("\",");
        out.push_str(&count.to_string());
        out.push(']');
    }
    out.push_str("]\n");
    out
}

fn run() -> u8 {
    let mut top = 0usize;
    let mut as_json = false;
    let mut paths: Vec<String> = Vec::new();
    let mut args = env::args().skip(1);

    while let Some(arg) = args.next() {
        match arg.as_str() {
            "--json" => as_json = true,
            "--top" => match args.next() {
                Some(value) if !value.is_empty() && value.bytes().all(|b| b.is_ascii_digit()) => {
                    top = value.parse().unwrap_or(0);
                }
                _ => {
                    eprintln!("error: --top needs a non-negative integer");
                    return 2;
                }
            },
            "--help" => {
                println!("usage: wordfreq [--top N] [--json] [FILE ...]");
                return 0;
            }
            _ if arg.starts_with('-') => {
                eprintln!("error: unknown option {}", arg);
                return 2;
            }
            _ => paths.push(arg),
        }
    }

    let text = if paths.is_empty() {
        let mut buffer = String::new();
        if io::stdin().read_to_string(&mut buffer).is_err() {
            eprintln!("error: cannot read stdin");
            return 2;
        }
        buffer
    } else {
        let mut all = String::new();
        for path in &paths {
            match fs::read_to_string(path) {
                Ok(part) => all.push_str(&part),
                Err(err) => {
                    eprintln!("error: {}", err);
                    return 2;
                }
            }
        }
        all
    };

    let counts = count_tokens(&text);
    let output = if as_json {
        format_json(&counts, top)
    } else {
        format_text(&counts, top)
    };
    if io::stdout().write_all(output.as_bytes()).is_err() {
        return 2;
    }
    0
}

fn main() -> ExitCode {
    ExitCode::from(run())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn simple_pins_exact_output() {
        let counts = count_tokens("Hello hello, WORLD! hello 42 42\n");
        assert_eq!(format_text(&counts, 0), "hello\t3\n42\t2\nworld\t1\n");
        assert_eq!(format_json(&counts, 0), "[[\"hello\",3],[\"42\",2],[\"world\",1]]\n");
    }

    #[test]
    fn ties_are_sorted_alphabetically() {
        let counts = count_tokens("b a a c b c d\n");
        assert_eq!(format_text(&counts, 0), "a\t2\nb\t2\nc\t2\nd\t1\n");
    }

    #[test]
    fn non_ascii_bytes_are_separators() {
        let counts = count_tokens("café naïve 日本語 café\n");
        assert_eq!(format_text(&counts, 0), "caf\t2\nna\t1\nve\t1\n");
    }

    #[test]
    fn top_and_empty() {
        let counts = count_tokens("b a a c b c d\n");
        assert_eq!(format_text(&counts, 2), "a\t2\nb\t2\n");
        assert_eq!(format_json(&counts, 2), "[[\"a\",2],[\"b\",2]]\n");
        let empty = count_tokens("");
        assert_eq!(format_text(&empty, 0), "");
        assert_eq!(format_json(&empty, 0), "[]\n");
    }
}

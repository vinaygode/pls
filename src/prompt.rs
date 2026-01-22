/// Extract the command from LLM output
pub fn extract_command(output: &str) -> String {
    // Clean up the output - remove any markdown formatting, extra whitespace
    let cleaned = output
        .trim()
        .trim_start_matches("```bash")
        .trim_start_matches("```sh")
        .trim_start_matches("```")
        .trim_end_matches("```")
        .trim();
    
    // If output contains newlines, take only the first line (the command)
    cleaned
        .lines()
        .next()
        .unwrap_or(cleaned)
        .trim()
        .to_string()
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_extract_command() {
        assert_eq!(extract_command("ls -la"), "ls -la");
        assert_eq!(extract_command("```bash\nls -la\n```"), "ls -la");
        assert_eq!(extract_command("ls -la\n"), "ls -la");
        assert_eq!(extract_command("  ls -la  "), "ls -la");
    }
}

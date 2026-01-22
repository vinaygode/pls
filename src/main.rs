mod llm;
mod prompt;

use anyhow::Result;
use clap::Parser;
use std::env;
use std::io::{self, BufRead, Write};

use crate::llm::LLM;

/// pls - Natural language to shell command translator
#[derive(Parser, Debug)]
#[command(name = "pls")]
#[command(author, version, about, long_about = None)]
struct Args {
    /// The natural language query describing what you want to do
    #[arg(required = true, num_args = 1..)]
    query: Vec<String>,
}

/// Prompt user for API key if not set
fn prompt_for_api_key() -> Result<String> {
    eprintln!("\x1b[33mGROQ_API_KEY not found.\x1b[0m");
    eprintln!();
    eprintln!("Get a free API key at: \x1b[36mhttps://console.groq.com/keys\x1b[0m");
    eprintln!();
    eprint!("Enter your GROQ API key: ");
    io::stderr().flush()?;
    
    let mut api_key = String::new();
    io::stdin().lock().read_line(&mut api_key)?;
    let api_key = api_key.trim().to_string();
    
    if api_key.is_empty() {
        anyhow::bail!("No API key provided");
    }
    
    // Detect shell and show appropriate command
    let shell = env::var("SHELL").unwrap_or_default();
    eprintln!();
    eprintln!("\x1b[32mTo save this permanently, run:\x1b[0m");
    eprintln!();
    
    if shell.contains("zsh") {
        eprintln!("  echo 'export GROQ_API_KEY=\"{}\"' >> ~/.zshrc && source ~/.zshrc", api_key);
    } else if shell.contains("bash") {
        eprintln!("  echo 'export GROQ_API_KEY=\"{}\"' >> ~/.bashrc && source ~/.bashrc", api_key);
    } else {
        // Show both options if shell is unknown
        eprintln!("  \x1b[90m# For Zsh:\x1b[0m");
        eprintln!("  echo 'export GROQ_API_KEY=\"{}\"' >> ~/.zshrc && source ~/.zshrc", api_key);
        eprintln!();
        eprintln!("  \x1b[90m# For Bash:\x1b[0m");
        eprintln!("  echo 'export GROQ_API_KEY=\"{}\"' >> ~/.bashrc && source ~/.bashrc", api_key);
    }
    eprintln!();
    
    Ok(api_key)
}

#[tokio::main]
async fn main() -> Result<()> {
    let args = Args::parse();
    
    // Join all query words into a single string
    let query = args.query.join(" ");

    // Check for API key, prompt if missing
    let api_key = match env::var("GROQ_API_KEY") {
        Ok(key) if !key.is_empty() => key,
        _ => prompt_for_api_key()?,
    };

    // Create the LLM client with the API key
    let llm = LLM::with_key(api_key)?;

    // Show thinking indicator on stderr (so it doesn't pollute stdout)
    eprint!("\x1b[90mThinking...\x1b[0m");
    io::stderr().flush()?;

    // Generate the command
    let command = llm.generate(&query, 100).await?;
    
    // Clear the thinking message
    eprint!("\r\x1b[K");
    io::stderr().flush()?;

    // Handle UNCLEAR responses
    if command.starts_with("UNCLEAR:") {
        let reason = command.trim_start_matches("UNCLEAR:").trim();
        eprintln!("\x1b[33mCouldn't understand: {}\x1b[0m", reason);
        std::process::exit(1);
    }

    // Output just the command to stdout
    println!("{}", command);

    Ok(())
}

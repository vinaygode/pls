use anyhow::{Context, Result};
use serde::{Deserialize, Serialize};
use std::env;

use crate::prompt::extract_command;

const GROQ_API_URL: &str = "https://api.groq.com/openai/v1/chat/completions";
const DEFAULT_MODEL: &str = "llama-3.1-8b-instant";

/// LLM client for Groq API
pub struct LLM {
    client: reqwest::Client,
    api_key: String,
    model: String,
}

#[derive(Serialize)]
struct ChatMessage {
    role: String,
    content: String,
}

#[derive(Serialize)]
struct ChatRequest {
    model: String,
    messages: Vec<ChatMessage>,
    max_tokens: u32,
    temperature: f32,
}

#[derive(Deserialize)]
struct ChatChoice {
    message: ChatMessageResponse,
}

#[derive(Deserialize)]
struct ChatMessageResponse {
    content: String,
}

#[derive(Deserialize)]
struct ChatResponse {
    choices: Vec<ChatChoice>,
}

#[derive(Deserialize)]
struct ErrorDetail {
    message: String,
}

#[derive(Deserialize)]
struct ErrorResponse {
    error: ErrorDetail,
}

impl LLM {
    /// Create a new LLM client with the provided API key
    pub fn with_key(api_key: String) -> Result<Self> {
        let model = env::var("PLS_MODEL").unwrap_or_else(|_| DEFAULT_MODEL.to_string());
        let client = reqwest::Client::new();

        Ok(Self {
            client,
            api_key,
            model,
        })
    }

    /// Generate a shell command from a natural language query
    pub async fn generate(&self, query: &str, _max_tokens: usize) -> Result<String> {
        let system_prompt = r#"You are a shell command translator. Convert natural language to a single shell command.

Rules:
- Output ONLY the shell command, nothing else
- No explanations, no markdown, no code blocks
- Just the raw command that can be executed directly
- If unclear, output: UNCLEAR: <reason>

Examples:
- "list files" -> ls
- "show hidden files" -> ls -la  
- "find large files" -> find . -size +100M
- "disk usage" -> df -h"#;

        let request = ChatRequest {
            model: self.model.clone(),
            messages: vec![
                ChatMessage {
                    role: "system".to_string(),
                    content: system_prompt.to_string(),
                },
                ChatMessage {
                    role: "user".to_string(),
                    content: query.to_string(),
                },
            ],
            max_tokens: 100,
            temperature: 0.0, // Deterministic output
        };

        let response = self
            .client
            .post(GROQ_API_URL)
            .header("Authorization", format!("Bearer {}", self.api_key))
            .header("Content-Type", "application/json")
            .json(&request)
            .send()
            .await
            .context("Failed to send request to Groq API")?;

        let status = response.status();
        let body = response.text().await?;

        if !status.is_success() {
            if let Ok(error) = serde_json::from_str::<ErrorResponse>(&body) {
                anyhow::bail!("Groq API error: {}", error.error.message);
            }
            anyhow::bail!("Groq API error ({}): {}", status, body);
        }

        let chat_response: ChatResponse = serde_json::from_str(&body)
            .context("Failed to parse Groq API response")?;

        let output = chat_response
            .choices
            .first()
            .map(|c| c.message.content.clone())
            .unwrap_or_default();

        Ok(extract_command(&output))
    }
}

#[cfg(test)]
mod tests {
    // Tests would require API key, so we skip them here
}

use std::env;
use reqwest::header::{CONTENT_TYPE, CONTENT_LENGTH};
use serde_urlencoded;
use tokio;
use regex::Regex;

#[tokio::main]
async fn main() -> Result<(), Box<dyn std::error::Error>> {
    dotenvy::dotenv().ok();
    let key = env::var("SENDKEY").unwrap();
    let ret = sc_send("主人服务器宕机了 via Rust".to_string(), "第一行\n\n第二行".to_string(), key).await?;
    println!("{}", ret);
    Ok(())
}

/// 按 SendKey 前缀解析推送入口（逻辑对齐 serverchan-sdk）：
///   scx-<uid>-<token>  → Server酱 Max   : https://<uid>.max.ft07.com/<key>.send
///   sctp<uid>t<token>  → Server酱³(SC3) : https://<uid>.push.ft07.com/send/<key>.send
///   其余（SCT…）        → Server酱Turbo : https://sctapi.ftqq.com/<key>.send
///
/// 注意：Max 的 key 区分大小写，不要做大小写转换。
fn resolve_url(key: &str) -> Result<String, Box<dyn std::error::Error>> {
    let k = key.trim();

    if k.starts_with("scx-") {
        let re = Regex::new(r"^scx-([1-9][0-9]{0,19})-(.+)$")?;
        if let Some(captures) = re.captures(k) {
            return Ok(format!("https://{}.max.ft07.com/{}.send", &captures[1], k));
        }
        return Err("Invalid sendkey format for \"scx-\" (expected scx-<uid>-<token>).".into());
    }

    if k.starts_with("sctp") {
        let re = Regex::new(r"^sctp(\d+)t")?;
        if let Some(captures) = re.captures(k) {
            return Ok(format!("https://{}.push.ft07.com/send/{}.send", &captures[1], k));
        }
        return Err("Invalid sendkey format for \"sctp\".".into());
    }

    Ok(format!("https://sctapi.ftqq.com/{}.send", k))
}

async fn sc_send(text: String, desp: String, key: String) -> Result<String, Box<dyn std::error::Error>> {
    let params = [("text", text), ("desp", desp)];
    let post_data = serde_urlencoded::to_string(params)?;
    let url = resolve_url(&key)?;
    let client = reqwest::Client::new();
    let res = client.post(&url)
        .header(CONTENT_TYPE, "application/x-www-form-urlencoded")
        .header(CONTENT_LENGTH, post_data.len() as u64)
        .body(post_data)
        .send()
        .await?;
    let data = res.text().await?;
    Ok(data)
}
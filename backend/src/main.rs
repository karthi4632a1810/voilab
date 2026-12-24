use axum::{routing::get, Json, Router};
use serde::Serialize;
use std::{env, net::SocketAddr};
use tokio::net::TcpListener;
use tower_http::{cors::CorsLayer, trace::TraceLayer};
use tracing_subscriber::EnvFilter;

#[derive(Serialize)]
struct HealthResponse {
    status: &'static str,
    service: &'static str,
}

async fn health() -> Json<HealthResponse> {
    Json(HealthResponse { status: "ok", service: "voilab-api" })
}

async fn ready() -> Json<HealthResponse> {
    // TODO: verify PostgreSQL, Redis, and object storage before reporting ready.
    Json(HealthResponse { status: "ready", service: "voilab-api" })
}

#[tokio::main]
async fn main() {
    tracing_subscriber::fmt()
        .with_env_filter(EnvFilter::try_from_default_env().unwrap_or_else(|_| EnvFilter::new("info")))
        .init();

    let app = Router::new()
        .route("/health", get(health))
        .route("/ready", get(ready))
        .layer(TraceLayer::new_for_http())
        .layer(CorsLayer::permissive());

    let host = env::var("API_HOST").unwrap_or_else(|_| "0.0.0.0".to_string());
    let port = env::var("API_PORT").unwrap_or_else(|_| "8080".to_string());
    let address: SocketAddr = format!("{host}:{port}").parse().expect("invalid API bind address");
    let listener = TcpListener::bind(address).await.expect("failed to bind API listener");

    tracing::info!(%address, "VOILAB API listening");
    axum::serve(listener, app).await.expect("API server failed");
}

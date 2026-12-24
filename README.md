# VOILAB

AI-assisted radiology reporting with mandatory template-first dictation, doctor-controlled approval, immutable report versions, and scheduled WhatsApp delivery through WATI.

Clinical safety: VOILAB creates drafts. A qualified doctor must review and approve every report before delivery. AI output is never a final clinical decision.

## Workflow
1. Import patient and pending examination details from PRULAB using a read-only adapter.
2. Select patient and pending examination.
3. Select and pin the fixed template version before opening recording.
4. Record in-browser or upload audio from an external recorder.
5. Preserve original audio; send a separate processing copy to Sarvam STT.
6. Save raw transcript; human corrections never overwrite it.
7. Use Gemini for structured findings and template population, with server-side schema validation.
8. Generate a draft; doctor reviews audio, transcript, findings, and document.
9. Approval creates an immutable version and schedules WATI delivery for three hours later.
10. Editing an approved report creates a new draft version, cancels its old pending delivery, and requires reapproval. Only the latest approved version may be sent.

## Navigation
Dashboard · Patient · Templates · Reports · Whatsapp

## Stack
- React + TypeScript + Vite
- Rust + Axum + Tokio API
- PostgreSQL
- Redis for background jobs
- MinIO / S3-compatible private object storage
- Sarvam STT, Google Gemini, WATI

## Quick start
Requirements: Docker Engine and Docker Compose.

1. Copy .env.example to .env and change local passwords.
2. Run: docker compose up --build
3. Web: http://localhost:5173
4. API health: http://localhost:8080/health
5. MinIO console: http://localhost:9001

This is an initial foundation scaffold, not a production-ready clinical system. Authentication, provider integrations, background workers, document generation, and security hardening remain to be implemented and tested before real patient data is used.

## Security baseline
- Never commit credentials, patient data, audio, or reports.
- Keep PostgreSQL, Redis, and MinIO private in production.
- Use read-only PRULAB access initially.
- Apply RBAC and resource-level authorization to every patient/report endpoint.
- Keep PHI out of logs and provider requests unless agreements and privacy review permit it.
- Store original recordings and approved report versions immutably.
- Require doctor reapproval after every manual change to an approved report.
- Use short-lived signed links for patient access; never publish object URLs in WhatsApp.
- Confirm applicable Indian healthcare, privacy, consent, and retention requirements with hospital compliance.

## Statuses
PENDING, RECORDING, PROCESSING, DRAFT, APPROVED, SENT, FAILED, REQUIRES_CLARIFICATION.

The WhatsApp countdown is derived from server-side scheduled_at, never maintained only in the browser.

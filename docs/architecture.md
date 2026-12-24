# VOILAB Architecture

## Decisions
- Start as a modular monolith. Do not split into microservices without measured need.
- Rust Axum API owns authentication, authorization, validation, business rules, and state transitions.
- React is a presentation client; provider secrets never enter browser code.
- PostgreSQL is the source of truth for workflow, report versions, approvals, and delivery schedules.
- Redis carries background job IDs, not patient names or report text.
- MinIO/S3 stores original audio and generated documents in private buckets.
- A separate worker handles transcription, AI extraction, document generation, and WATI delivery.
- PRULAB integration is read-only initially and isolated behind an adapter.

## Mandatory template-first rule
The recording endpoint must reject an examination unless an active template version has been selected and persisted. Pin that template version to the examination before recording. Later template edits must not change an in-progress examination.

## Approval and WhatsApp delivery
1. AI output creates a draft only.
2. Doctor approval is a server-side transition requiring an authenticated radiologist role.
3. Approval creates an immutable report version and schedules delivery at approved_at plus three hours.
4. Manual edits to an approved report create a new draft version and cancel the old pending delivery.
5. Reapproval schedules a new three-hour delay for the new approved version.
6. Immediately before sending, the worker rechecks that the delivery references the current approved report version.
7. Use an idempotency key based on delivery ID/version to prevent duplicate sends.
8. Record WATI acceptance separately from final handset delivery receipts if the provider exposes both.

## Data protection
- Minimize local patient data; keep PRULAB external IDs and only necessary snapshots.
- Encrypt phone numbers and sensitive fields with managed encryption keys.
- Never log audio, transcript text, phone numbers, access tokens, or report contents.
- Issue short-lived signed object URLs only after authorization.
- Add hospital/tenant scoping before multi-site use.
- Agree retention and deletion rules with hospital compliance.
- Review Sarvam, Google, and WATI data-processing terms before transmitting patient data.

## Modules
auth, integration/prulab, patients, examinations, templates, recordings, transcription, ai, reports, delivery, audit.

## Scaffold status
This first commit contains a React dashboard shell, Axum health endpoint, Docker Compose development dependencies, and initial schema. Authentication, PRULAB, AI providers, background workers, DOCX/PDF generation, WATI, and production security controls are not yet implemented.

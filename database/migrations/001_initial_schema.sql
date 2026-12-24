CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE IF NOT EXISTS app_users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  email TEXT NOT NULL UNIQUE,
  display_name TEXT NOT NULL,
  role TEXT NOT NULL CHECK (role IN ('ADMIN','RADIOLOGIST','STENOGRAPHER','STAFF')),
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS patients (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  external_patient_id TEXT NOT NULL UNIQUE,
  display_name TEXT NOT NULL,
  date_of_birth DATE,
  sex TEXT,
  phone_encrypted BYTEA,
  source_system TEXT NOT NULL DEFAULT 'PRULAB',
  snapshot_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS templates (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  code TEXT NOT NULL UNIQUE,
  name TEXT NOT NULL,
  modality TEXT NOT NULL,
  examination_code TEXT NOT NULL,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_by UUID REFERENCES app_users(id),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS template_versions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  template_id UUID NOT NULL REFERENCES templates(id),
  version_number INTEGER NOT NULL CHECK (version_number > 0),
  object_key TEXT NOT NULL,
  checksum_sha256 TEXT NOT NULL,
  created_by UUID REFERENCES app_users(id),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(template_id, version_number)
);

CREATE TABLE IF NOT EXISTS examinations (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  patient_id UUID NOT NULL REFERENCES patients(id),
  external_test_id TEXT NOT NULL UNIQUE,
  examination_code TEXT NOT NULL,
  examination_name TEXT NOT NULL,
  modality TEXT,
  status TEXT NOT NULL DEFAULT 'PENDING' CHECK (status IN ('PENDING','RECORDING','PROCESSING','DRAFT','APPROVED','SENT','FAILED','REQUIRES_CLARIFICATION')),
  selected_template_version_id UUID REFERENCES template_versions(id),
  assigned_to UUID REFERENCES app_users(id),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  CHECK (status = 'PENDING' OR selected_template_version_id IS NOT NULL)
);

CREATE TABLE IF NOT EXISTS recordings (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  examination_id UUID NOT NULL REFERENCES examinations(id),
  original_object_key TEXT NOT NULL,
  normalized_object_key TEXT,
  sha256 TEXT NOT NULL,
  mime_type TEXT NOT NULL,
  duration_ms BIGINT,
  recorded_by UUID REFERENCES app_users(id),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS transcripts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  recording_id UUID NOT NULL REFERENCES recordings(id),
  raw_text TEXT NOT NULL,
  corrected_text TEXT,
  language_code TEXT,
  provider TEXT NOT NULL,
  provider_request_id TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS reports (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  examination_id UUID NOT NULL UNIQUE REFERENCES examinations(id),
  current_version_id UUID,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS report_versions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  report_id UUID NOT NULL REFERENCES reports(id),
  version_number INTEGER NOT NULL CHECK (version_number > 0),
  status TEXT NOT NULL CHECK (status IN ('DRAFT','APPROVED','SUPERSEDED')),
  findings_json JSONB NOT NULL DEFAULT '{}'::jsonb,
  report_text TEXT,
  docx_object_key TEXT,
  pdf_object_key TEXT,
  checksum_sha256 TEXT,
  template_version_id UUID NOT NULL REFERENCES template_versions(id),
  created_by UUID REFERENCES app_users(id),
  approved_by UUID REFERENCES app_users(id),
  approved_at TIMESTAMPTZ,
  change_reason TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(report_id, version_number),
  CHECK (status <> 'APPROVED' OR (approved_by IS NOT NULL AND approved_at IS NOT NULL))
);

ALTER TABLE reports ADD CONSTRAINT reports_current_version_fk
  FOREIGN KEY (current_version_id) REFERENCES report_versions(id)
  DEFERRABLE INITIALLY DEFERRED;

CREATE TABLE IF NOT EXISTS report_deliveries (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  report_version_id UUID NOT NULL REFERENCES report_versions(id),
  channel TEXT NOT NULL CHECK (channel = 'WATI_WHATSAPP'),
  status TEXT NOT NULL CHECK (status IN ('SCHEDULED','SENDING','SENT','FAILED','CANCELLED')),
  scheduled_at TIMESTAMPTZ NOT NULL,
  sent_at TIMESTAMPTZ,
  provider_message_id TEXT,
  attempt_count INTEGER NOT NULL DEFAULT 0,
  last_error_code TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_examinations_status_created ON examinations(status, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_examinations_patient ON examinations(patient_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_recordings_examination ON recordings(examination_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_report_versions_report ON report_versions(report_id, version_number DESC);
CREATE INDEX IF NOT EXISTS idx_deliveries_due ON report_deliveries(status, scheduled_at);

CREATE TABLE IF NOT EXISTS audit_events (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  actor_user_id UUID REFERENCES app_users(id),
  subject_type TEXT NOT NULL,
  subject_id UUID NOT NULL,
  action TEXT NOT NULL,
  metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
  occurred_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

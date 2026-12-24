import { Activity, AudioLines, CheckCircle2, Clock3, FileAudio, FileText, LayoutDashboard, MessageCircle, Mic, Search, Settings2, Users, Layers3, ChevronRight } from "lucide-react";

const nav = [
  { label: "Dashboard", icon: LayoutDashboard, active: true },
  { label: "Patient", icon: Users },
  { label: "Templates", icon: Layers3 },
  { label: "Reports", icon: FileText },
  { label: "Whatsapp", icon: MessageCircle },
];

const stats = [
  { label: "Processing", value: "08", note: "Audio and AI jobs", icon: Activity, tone: "violet" },
  { label: "Draft", value: "12", note: "Awaiting doctor review", icon: FileText, tone: "amber" },
  { label: "Approved", value: "34", note: "Ready for delivery", icon: CheckCircle2, tone: "green" },
  { label: "Scheduled", value: "19", note: "WhatsApp countdown active", icon: Clock3, tone: "blue" },
];

const reports = [
  { patient: "Master. Mugunthan", id: "DEMO-002210", exam: "X-Ray Chest AP", template: "Chest AP - Normal", status: "Approved", time: "02:59:14" },
  { patient: "Mrs. Lakshmi", id: "DEMO-002211", exam: "X-Ray Abdomen AP", template: "Abdomen AP", status: "Processing", time: "—" },
  { patient: "Baby", id: "DEMO-002212", exam: "Soft Tissue Neck", template: "Adenoid - LAT", status: "Draft", time: "—" },
  { patient: "Mr. Ramesh", id: "DEMO-002213", exam: "Ascending Urethrography", template: "Urethrography - Stricture", status: "Approved", time: "00:47:36" },
];

export default function App() {
  return <div className="app-shell">
    <aside className="sidebar">
      <div className="brand"><AudioLines size={28} /><span>VOI<span className="brand-accent">LAB</span></span></div>
      <div className="workspace-label">WORKSPACE</div>
      <nav>{nav.map(({ label, icon: Icon, active }) => <a className={active ? "nav-link active" : "nav-link"} href="#" key={label}><Icon size={19} /><span>{label}</span>{active && <span className="nav-dot" />}</a>)}</nav>
      <div className="sidebar-bottom"><div className="avatar">DR</div><div><strong>Radiologist</strong><small>Clinical workspace</small></div><Settings2 size={17} /></div>
    </aside>
    <main className="main-content">
      <header className="topbar">
        <div><p className="eyebrow">OVERVIEW / DASHBOARD</p><h1>Good morning, Doctor</h1><p className="muted">Here is today's reporting activity.</p></div>
        <div className="top-actions"><span className="date-pill">Clinical workspace · Demo data</span><button className="icon-button" aria-label="Search"><Search size={18} /></button><div className="avatar">DR</div></div>
      </header>
      <section className="welcome-panel">
        <div><span className="panel-kicker">VOILAB REPORTING WORKSPACE</span><h2>Clarity from dictation<br />to approved report.</h2><p>One controlled workflow for patient examinations, voice transcription, report review and delivery.</p></div>
        <div className="waveform" aria-hidden="true">{Array.from({ length: 30 }, (_, i) => <i key={i} style={{ height: String(18 + ((i * 17) % 48)) + "px" }} />)}</div>
      </section>
      <section className="section-heading"><div><h2>Today's overview</h2><p className="muted">Live operational snapshot · illustrative data</p></div><button className="subtle-button">View reports <ChevronRight size={16} /></button></section>
      <section className="stats-grid">{stats.map(({ label, value, note, icon: Icon, tone }) => <article className="stat-card" key={label}><div className={"stat-icon " + tone}><Icon size={19} /></div><p>{label}</p><strong>{value}</strong><small>{note}</small></article>)}</section>
      <section className="content-grid">
        <article className="surface reports-panel">
          <div className="surface-heading"><div><h2>Recent examinations</h2><p className="muted">Latest report activity across the workspace</p></div><button className="subtle-button">All reports <ChevronRight size={16} /></button></div>
          <div className="table-wrap"><table><thead><tr><th>Patient</th><th>Examination</th><th>Template</th><th>Status</th><th>WATI delivery</th></tr></thead><tbody>{reports.map((r) => <tr key={r.id}><td><strong>{r.patient}</strong><small>{r.id}</small></td><td>{r.exam}</td><td>{r.template}</td><td><span className={"status " + r.status.toLowerCase()}>{r.status}</span></td><td>{r.status === "Approved" ? <span className="countdown"><Clock3 size={14} />{r.time}</span> : "—"}</td></tr>)}</tbody></table></div>
        </article>
        <article className="surface activity-panel"><div className="surface-heading"><div><h2>Workflow activity</h2><p className="muted">Examination processing stages</p></div></div><div className="activity-list">
          <div><span className="activity-icon"><Users size={17} /></span><div><strong>Patient and test selection</strong><small>Pending examinations from PRULAB</small></div><CheckCircle2 className="complete" size={17} /></div>
          <div><span className="activity-icon"><Layers3 size={17} /></span><div><strong>Fixed template selection</strong><small>Required before recording starts</small></div><CheckCircle2 className="complete" size={17} /></div>
          <div><span className="activity-icon"><Mic size={17} /></span><div><strong>Voice and transcription</strong><small>Browser mic or external audio · Sarvam</small></div><Clock3 className="waiting" size={17} /></div>
          <div><span className="activity-icon"><FileAudio size={17} /></span><div><strong>AI report draft</strong><small>Structured findings · Gemini</small></div><Clock3 className="waiting" size={17} /></div>
        </div></article>
      </section>
      <footer>VOILAB · Foundation build <span>Demo data only · Not for clinical use</span></footer>
    </main>
  </div>;
}

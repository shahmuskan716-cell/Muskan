<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.Job, DAO.DaoJobs" %>
<%
    // ── Admin session guard ──────────────────────────────────────────
    String adminUser = (String) session.getAttribute("un");
    if (adminUser == null) adminUser = (String) session.getAttribute("username");
    if (adminUser == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    // ── Load job by ID ───────────────────────────────────────────────
    String jobId = request.getParameter("id");
    if (jobId == null || jobId.isBlank()) {
        response.sendRedirect("viewalljobs.jsp?error=Please+select+a+job+to+update.");
        return;
    }

    Job job = null;
    try {
        job = DaoJobs.getJobById(Integer.parseInt(jobId.trim()));
    } catch (Exception e) {
        response.sendRedirect("viewalljobs.jsp?error=" + java.net.URLEncoder.encode("Error loading job: " + e.getMessage(), "UTF-8"));
        return;
    }

    if (job == null) {
        response.sendRedirect("viewalljobs.jsp?error=Job+not+found.");
        return;
    }

    // ── Inline alert params ──────────────────────────────────────────
    String alertMsg = request.getParameter("msg");
    String alertErr = request.getParameter("error");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Edit Job #<%= jobId %> - Elevate Workforce Admin</title>
    <meta name="description" content="Update job listing details, salary, and requirements.">

    <!-- Google Fonts & Bootstrap -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">

    <!-- Modern Admin Stylesheet -->
    <link rel="stylesheet" href="admin-modern.css">

    <style>
        .form-label { color: #374151; }
        .char-counter { font-size: 0.75rem; color: #9ca3af; }
        .char-counter.warn { color: #f59e0b; }
        .char-counter.danger { color: #ef4444; }
        .field-hint { font-size: 0.72rem; color: #9ca3af; margin-top: 3px; }
        .save-btn {
            background: linear-gradient(135deg, #6366f1, #4f46e5);
            border: none;
            transition: all 0.2s ease;
        }
        .save-btn:hover {
            background: linear-gradient(135deg, #4f46e5, #3730a3);
            transform: translateY(-1px);
            box-shadow: 0 4px 12px rgba(99,102,241,0.4);
        }
        .badge-type {
            font-size: 0.75rem;
            padding: 4px 10px;
            border-radius: 20px;
        }
    </style>
</head>
<body>
    <div class="admin-wrapper">
        <jsp:include page="admin-sidebar.jsp" />

        <div class="admin-main">
            <jsp:include page="admin-topbar.jsp" />

            <main class="admin-content">

                <!-- Breadcrumb -->
                <nav aria-label="breadcrumb" class="mb-3">
                    <ol class="breadcrumb small">
                        <li class="breadcrumb-item"><a href="dashboard.jsp" class="text-decoration-none">Dashboard</a></li>
                        <li class="breadcrumb-item"><a href="viewalljobs.jsp" class="text-decoration-none">All Jobs</a></li>
                        <li class="breadcrumb-item active">Edit Job #<%= jobId %></li>
                    </ol>
                </nav>

                <!-- Page Header -->
                <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-center gap-2 mb-4">
                    <div>
                        <h2 class="fw-bold mb-1">
                            <i class="bi bi-pencil-square me-2 text-primary"></i>Edit Job Listing
                            <span class="badge bg-primary-subtle text-primary border rounded-pill small ms-2">#<%= jobId %></span>
                        </h2>
                        <p class="text-muted mb-0 small">Update vacancy details, compensation benchmarks, and job specifications.</p>
                    </div>
                    <a href="viewalljobs.jsp" class="btn btn-outline-secondary rounded-pill px-4 btn-sm fw-semibold">
                        <i class="bi bi-arrow-left me-1"></i> Back to All Jobs
                    </a>
                </div>

                <!-- Inline Alerts -->
                <% if (alertMsg != null && !alertMsg.isBlank()) { %>
                <div class="alert alert-success alert-dismissible fade show rounded-4 small mb-4" role="alert">
                    <i class="bi bi-check-circle-fill me-1"></i> <%= alertMsg %>
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div>
                <% } else if (alertErr != null && !alertErr.isBlank()) { %>
                <div class="alert alert-danger alert-dismissible fade show rounded-4 small mb-4" role="alert">
                    <i class="bi bi-exclamation-triangle-fill me-1"></i> <%= alertErr %>
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div>
                <% } %>

                <div class="row g-4">
                    <!-- Update Form -->
                    <div class="col-lg-8">
                        <div class="adm-card p-4 p-md-5">
                            <h5 class="fw-bold mb-4 border-bottom pb-3">
                                <i class="bi bi-file-earmark-text me-2 text-primary"></i>Job Details
                            </h5>

                            <form id="updateJobForm" action="../doUpdateJob" method="post" novalidate>
                                <input type="hidden" name="id" value="<%= jobId %>">

                                <div class="row g-3">
                                    <!-- Job Title -->
                                    <div class="col-md-6">
                                        <label for="title" class="form-label small fw-semibold">
                                            Job Title <span class="text-danger">*</span>
                                        </label>
                                        <div class="input-group">
                                            <span class="input-group-text bg-light text-muted"><i class="bi bi-briefcase"></i></span>
                                            <input type="text" id="title" name="title" class="form-control"
                                                   value="<%= job.getTitle() %>"
                                                   maxlength="120" required
                                                   placeholder="e.g. Senior Java Developer">
                                        </div>
                                        <div class="char-counter text-end mt-1" id="titleCounter"></div>
                                    </div>

                                    <!-- Company -->
                                    <div class="col-md-6">
                                        <label for="company" class="form-label small fw-semibold">
                                            Hiring Company <span class="text-danger">*</span>
                                        </label>
                                        <div class="input-group">
                                            <span class="input-group-text bg-light text-muted"><i class="bi bi-building"></i></span>
                                            <input type="text" id="company" name="company" class="form-control"
                                                   value="<%= job.getCompany() %>"
                                                   maxlength="100" required
                                                   placeholder="e.g. Leapfrog Technology">
                                        </div>
                                    </div>

                                    <!-- Location -->
                                    <div class="col-md-6">
                                        <label for="location" class="form-label small fw-semibold">
                                            Location <span class="text-danger">*</span>
                                        </label>
                                        <div class="input-group">
                                            <span class="input-group-text bg-light text-muted"><i class="bi bi-geo-alt"></i></span>
                                            <input type="text" id="location" name="location" class="form-control"
                                                   value="<%= job.getLocation() %>"
                                                   maxlength="100" required
                                                   placeholder="e.g. Kathmandu">
                                        </div>
                                    </div>

                                    <!-- Salary -->
                                    <div class="col-md-6">
                                        <label for="salary" class="form-label small fw-semibold">Monthly Salary (NPR)</label>
                                        <div class="input-group">
                                            <span class="input-group-text bg-light text-muted fw-semibold">NPR</span>
                                            <input type="number" id="salary" name="salary" class="form-control"
                                                   value="<%= (long) job.getSalary() %>"
                                                   min="0" step="500"
                                                   placeholder="e.g. 50000">
                                        </div>
                                        <div class="field-hint">Leave 0 if salary is negotiable.</div>
                                    </div>

                                    <!-- Employment Type -->
                                    <div class="col-md-6">
                                        <label for="type" class="form-label small fw-semibold">
                                            Employment Type <span class="text-danger">*</span>
                                        </label>
                                        <select id="type" name="type" class="form-select" required>
                                            <option value="" disabled>Select type...</option>
                                            <option value="Full-time"  <%= "Full-time".equalsIgnoreCase(job.getType())  ? "selected" : "" %>>Full-time</option>
                                            <option value="Part-time"  <%= "Part-time".equalsIgnoreCase(job.getType())  ? "selected" : "" %>>Part-time</option>
                                            <option value="Internship" <%= "Internship".equalsIgnoreCase(job.getType()) ? "selected" : "" %>>Internship</option>
                                            <option value="Remote"     <%= "Remote".equalsIgnoreCase(job.getType())     ? "selected" : "" %>>Remote</option>
                                            <option value="Contract"   <%= "Contract".equalsIgnoreCase(job.getType())   ? "selected" : "" %>>Contract</option>
                                            <option value="Freelance"  <%= "Freelance".equalsIgnoreCase(job.getType())  ? "selected" : "" %>>Freelance</option>
                                        </select>
                                    </div>

                                    <!-- Description -->
                                    <div class="col-12">
                                        <label for="description" class="form-label small fw-semibold">
                                            Job Description &amp; Requirements <span class="text-danger">*</span>
                                        </label>
                                        <textarea id="description" name="description" rows="8"
                                                  class="form-control" maxlength="5000" required
                                                  placeholder="Describe the role, responsibilities, qualifications, and any perks..."><%= job.getDescription() %></textarea>
                                        <div class="d-flex justify-content-between mt-1">
                                            <div class="field-hint">Be detailed — better descriptions attract more qualified applicants.</div>
                                            <div class="char-counter" id="descCounter"></div>
                                        </div>
                                    </div>

                                    <!-- Action Buttons -->
                                    <div class="col-12 mt-2 d-flex justify-content-end gap-2 pt-2 border-top">
                                        <a href="viewalljobs.jsp" class="btn btn-outline-secondary rounded-pill px-4 fw-semibold">
                                            <i class="bi bi-x-lg me-1"></i>Cancel
                                        </a>
                                        <button type="submit" id="saveBtn" class="btn btn-primary save-btn rounded-pill px-5 fw-bold shadow-sm">
                                            <i class="bi bi-cloud-arrow-up-fill me-2"></i>Save Changes
                                        </button>
                                    </div>
                                </div>
                            </form>
                        </div>
                    </div>

                    <!-- Job Summary Card -->
                    <div class="col-lg-4">
                        <div class="adm-card p-4">
                            <h6 class="fw-bold mb-3 border-bottom pb-2">
                                <i class="bi bi-info-circle me-2 text-primary"></i>Current Info
                            </h6>
                            <ul class="list-unstyled small mb-0" id="previewPanel">
                                <li class="mb-2">
                                    <span class="text-muted">Job ID</span><br>
                                    <strong>#<%= jobId %></strong>
                                </li>
                                <li class="mb-2">
                                    <span class="text-muted">Title</span><br>
                                    <strong id="previewTitle"><%= job.getTitle() %></strong>
                                </li>
                                <li class="mb-2">
                                    <span class="text-muted">Company</span><br>
                                    <strong id="previewCompany"><%= job.getCompany() %></strong>
                                </li>
                                <li class="mb-2">
                                    <span class="text-muted">Location</span><br>
                                    <strong id="previewLocation"><%= job.getLocation() %></strong>
                                </li>
                                <li class="mb-2">
                                    <span class="text-muted">Type</span><br>
                                    <span id="previewType" class="badge bg-primary-subtle text-primary border badge-type"><%= job.getType() %></span>
                                </li>
                                <li>
                                    <span class="text-muted">Salary</span><br>
                                    <strong id="previewSalary">NPR <%= String.format("%,.0f", job.getSalary()) %></strong>
                                </li>
                            </ul>
                        </div>

                        <!-- Tips Card -->
                        <div class="adm-card p-4 mt-3">
                            <h6 class="fw-bold mb-3">
                                <i class="bi bi-lightbulb-fill me-2 text-warning"></i>Tips
                            </h6>
                            <ul class="small text-muted ps-3 mb-0">
                                <li class="mb-1">Use a clear, specific job title.</li>
                                <li class="mb-1">Include required skills &amp; qualifications.</li>
                                <li class="mb-1">Mention perks and growth opportunities.</li>
                                <li>Accurate salary attracts more applicants.</li>
                            </ul>
                        </div>
                    </div>
                </div>

            </main>
        </div>
    </div>

    <!-- Scripts -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
    <script src="admin-modern.js"></script>
    <script>
        // ── Character Counters ────────────────────────────────────────
        function updateCounter(inputId, counterId, max) {
            const el = document.getElementById(inputId);
            const counter = document.getElementById(counterId);
            if (!el || !counter) return;
            function update() {
                const len = el.value.length;
                counter.textContent = len + ' / ' + max;
                counter.className = 'char-counter';
                if (len > max * 0.9) counter.classList.add('danger');
                else if (len > max * 0.75) counter.classList.add('warn');
            }
            el.addEventListener('input', update);
            update();
        }
        updateCounter('title', 'titleCounter', 120);
        updateCounter('description', 'descCounter', 5000);

        // ── Live Preview ──────────────────────────────────────────────
        const fields = { title: 'previewTitle', company: 'previewCompany', location: 'previewLocation' };
        Object.entries(fields).forEach(([id, previewId]) => {
            const el = document.getElementById(id);
            const preview = document.getElementById(previewId);
            if (el && preview) {
                el.addEventListener('input', () => {
                    preview.textContent = el.value || '—';
                });
            }
        });

        document.getElementById('type')?.addEventListener('change', function () {
            const pt = document.getElementById('previewType');
            if (pt) pt.textContent = this.value || '—';
        });

        document.getElementById('salary')?.addEventListener('input', function () {
            const ps = document.getElementById('previewSalary');
            if (ps) {
                const val = parseFloat(this.value);
                ps.textContent = isNaN(val) ? 'NPR 0' : 'NPR ' + val.toLocaleString('en-IN');
            }
        });

        // ── Form Validation ───────────────────────────────────────────
        document.getElementById('updateJobForm')?.addEventListener('submit', function (e) {
            const required = ['title', 'company', 'location', 'type', 'description'];
            let valid = true;
            required.forEach(id => {
                const el = document.getElementById(id);
                if (!el) return;
                if (!el.value.trim()) {
                    el.classList.add('is-invalid');
                    valid = false;
                } else {
                    el.classList.remove('is-invalid');
                }
            });
            if (!valid) {
                e.preventDefault();
                document.querySelector('.is-invalid')?.scrollIntoView({ behavior: 'smooth', block: 'center' });
                return;
            }
            const btn = document.getElementById('saveBtn');
            btn.disabled = true;
            btn.innerHTML = '<span class="spinner-border spinner-border-sm me-2"></span>Saving...';
        });
    </script>
</body>
</html>
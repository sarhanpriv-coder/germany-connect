# Use of AI (for the Milestone 3 PDF)

I used **Claude Code** (Anthropic's AI coding assistant, run in the terminal) as a helper for my part of the project, Component 1 (Academic Catalogue & Student Profiles) and Component 2 (Cooperation Agreements & Professor Visits).

**How I used it.**
- I gave it the Milestone 3 specification, the course's .NET lab guide and our team's Milestone 2 SQL scripts.
- I asked it to check that the scripts match the database we have loaded, and to list the exact parameters and messages of every procedure and function my pages call.
- After I approved its plan, it wrote first drafts of the controllers and views following the lab conventions and our existing PartnerUniversities example. It also built and tested each page against the database.
- It wrote study notes that I used to go through and understand every line.
- All stored procedures and functions are our team's own Milestone 2 work. The AI did not create or change any SQL object.

**Where it helped (files).**
- `Controllers/AcademicCatalogueController.cs`, `StudentProfileController.cs`, `AgreementsController.cs`, `ProfessorVisitsController.cs`, `ActAsController.cs`
- The views under `Views/AcademicCatalogue`, `Views/StudentProfile`, `Views/Agreements`, `Views/ProfessorVisits` and `Views/ActAs`
- `Views/Shared/_RoleMenu.cshtml` and `_Messages.cshtml`, plus small edits to `_Layout.cshtml`, `Views/Home/Index.cshtml` and `HomeController.cs`
- `Helpers/CurrentUser.cs` and the result classes `Models/*Result.cs`
- Two lines in `Program.cs` (Session) and the role check in `PartnerUniversitiesController.cs`

I reviewed this code, tested the pages myself, and can explain how each part works.

> **Before you submit:** only keep the last paragraph if it is true. Adjust the wording to describe what you actually did, for example which parts you rewrote yourself.

---

## Component 5 — Research, Notifications & Dashboards

I used **Claude** (Anthropic's AI assistant) as a helper for Component 5. I gave it the Milestone 3 specification, our Milestone 2 `Procedures.sql`/`Tables.sql` and the existing project, and asked it to write first drafts of the controllers and views in the same style as Components 1 and 2. I reviewed the code and can explain it (see `docs/STUDY_NOTES_Component5.md`). It did not create or change any SQL object.

**Files it helped with.**
- `Controllers/ResearchController.cs`, `NotificationsController.cs`, `DashboardsController.cs`
- `Views/Research/*`, `Views/Notifications/*`, `Views/Dashboards/*`
- `Models/Component5Results.cs`
- Small edits: `Helpers/CurrentUser.cs` (two new role names), `Controllers/ActAsController.cs` and `Views/ActAs/Index.cshtml` (two new role cards), `Views/Shared/_RoleMenu.cshtml` (new links + unread badge), `Views/Shared/_Messages.cshtml` (`TempData["Success"]`)

> Edit this paragraph so it describes what you really did and wrote yourself.

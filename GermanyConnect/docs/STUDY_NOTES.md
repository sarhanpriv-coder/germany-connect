# Study notes — Milestone 3, Components 1 and 2

These notes explain every file I built for Component 1 (Academic Catalogue and Student Profiles) and Component 2 (Cooperation Agreements and Professor Visits). Read them next to the code.

---

## 1. The big picture: how one request flows

Every page follows the same five steps.

```
 Browser form  ──POST──►  Controller action  ──►  ProcRunner.Run(...)  ──►  Stored procedure in SQL Server
     ▲                         │  (1) role check                                  │  PRINTs a message
     │                         │  (2) C# validation                               ▼
     └──── View (.cshtml) ◄────┘  (4) ViewBag.Success / ViewBag.Error  ◄── (3) message text comes back
```

1. **Form.** The user fills a form in a view (`.cshtml`) and clicks the button. The browser sends a **POST** to the controller action with the same name.
2. **Role check.** The first line of every action asks `CurrentUser.Is(...)`. If the user has the wrong role, they are sent to the role page with a message. This blocks the action even if someone types the URL by hand.
3. **C# validation.** Before touching the database, the action checks required fields, number ranges, date order and text lengths. If something is wrong, it puts a message in `ViewBag.Error` and shows the form again with the typed values kept.
4. **Procedure.** `ProcRunner.Run(_db, "ProcName", P("@param", value), ...)` runs the stored procedure and returns everything it **PRINT**ed. Our procedures never throw errors; they PRINT them. A message containing "success" means it worked (`ProcRunner.Succeeded`).
5. **View.** The message goes into `ViewBag.Success` (green box) or `ViewBag.Error` (red box, plus a sentence saying how to fix it). `return View(...)` shows the page again.

**Read-only pages** (functions) use a GET request and `_db.Database.SqlQuery<ResultClass>($"SELECT * FROM dbo.FunctionName({id})")`. EF sends `{id}` as a SQL parameter, so it is safe from SQL injection. Each row becomes an object of a small result class in `Models/`.

**Why a GET/POST pair?** The GET action shows the empty form. The POST action receives the submitted form. Both have the same name, so they share one view, as the lab guide's convention says: the view is found by controller name + action name.

---

## 2. Shared files

### Helpers/CurrentUser.cs — "who is using the site"

| Line(s) | What it does |
|---|---|
| `public const string Admin = "System Admin";` (and 3 more) | The four role names, written once so we never misspell them. |
| `Role(...)`, `PersonId(...)`, `Name(...)` | Read the role, person id and name saved in the **Session**. Session is a small store on the server, linked to the browser by a cookie. |
| `Is(http, role)` | True if the current role equals `role`. Used at the top of every action. |
| `SignIn(...)` | Saves role, name and person id into the Session. Called by the Act-as page. |
| `SignOut(...)` | Clears the Session. |
| `Deny(controller, neededRole)` | Puts an error message in **TempData** (it survives one redirect) and redirects to the role page. |

**Why one helper?** The teammate's real login will only have to change this file, for example to read the logged-in user instead of the Session. Every controller keeps calling the same methods.

### Program.cs (2 additions)
- `builder.Services.AddDistributedMemoryCache(); builder.Services.AddSession();` registers Session. It needs a memory cache to store its data.
- `app.UseSession();` (after `UseRouting`) turns Session on for each request.

### Controllers/ActAsController.cs — temporary role picker
- **GET `Index()`**: fills three dropdowns from the database: students, GIU academics (who can be cooperation coordinators, because `Cooperation_Agreement.coordinator_id` references `GIU_Academic`), and partner professors with their university. `return View((object?)role)` passes the current role as the model. The `(object?)` cast is needed because `View("text")` would mean "a view called text".
- **POST `Index(role, personId)`**: Admin needs no person. For the other roles it checks with `_db.Students.Any(...)` (etc.) that the person really has that role. Then it saves them with `SignIn` and goes to Home.
- **POST `Leave()`**: clears the role.

### Views/Shared/_RoleMenu.cshtml — role-based navbar
- `string? role = CurrentUser.Role(Context);` reads the role.
- `@if (role == CurrentUser.Admin) { ... } else if (...)` prints only the links of that role, as Bootstrap dropdown menus. `asp-controller` and `asp-action` build the link URLs, so pages are reached only by clicking.

### Views/Shared/_Messages.cshtml
Shows `ViewBag.Info` (blue), `ViewBag.Success` (green), `ViewBag.Error` (red) and `TempData["Error"]` (red, after a redirect). Every page includes it with `<partial name="_Messages" />`, so all pages show messages the same way.

### Views/Shared/_Layout.cshtml (changed)
The navbar now includes `_RoleMenu`. On the right it shows "Role: Name", or "Choose role", which links to the Act-as page.

### Models/*Result.cs (4 files)
`MyProfileResult`, `ExpiringAgreementResult`, `PartnerHistoryResult` and `VisitAgendaResult` each hold **one row returned by a SQL function**. `[Column("person_id")]` tells EF which SQL column fills which C# property, because SQL uses `snake_case` and C# uses `PascalCase`. They have no table, so they are not in `AppDbContext`.

---

## 3. Component 1 — AcademicCatalogueController (System Admin)

### AddProgram

```csharp
[HttpGet] public IActionResult AddProgram()
```
1. `if (!CurrentUser.Is(HttpContext, CurrentUser.Admin)) return CurrentUser.Deny(...)`: only admins.
2. `LoadDepartments();` fills `ViewBag.Departments` with a `SelectList` (value = `DeptId`, text = "Department (Faculty)").
3. `return View(new Models.Program());` gives an empty model, so the form starts empty. We write `Models.Program` because plain `Program` is the startup class in `Program.cs`.

```csharp
[HttpPost] public IActionResult AddProgram(Models.Program program)
```
1. Role check again. A POST can be sent without opening the page, so it must be checked too.
2. **Model binding**: ASP.NET fills `program.Name`, `program.DegreeLevel` and the other fields from the form inputs with the same names (made by `asp-for`).
3. Validation chain (`if / else if`): name required, at most 150 characters; degree level one of `Bachelor, Master, PhD`; credit hours 1–400; department must exist (`_db.Departments.Any(...)`); description at most 500 characters. Each limit matches the procedure's parameter size.
4. On error: `ViewBag.Error = error; return View(program);` shows the same form with the user's values kept.
5. `ProcRunner.Run(_db, "AddProgram", P("@name", ...), ...)` uses exactly the parameter names from `Procedures.sql`.
6. If the message contains "success" (`PROGRAM ADDED SUCCESSFULLY`), show it in green and give an empty form. Otherwise show the procedure's message in red, plus "Check the values above and submit again."

**View `AddProgram.cshtml`.** `@model GermanyConnect.Models.Program` is at the top (lab guide rule). `asp-for="Name"` creates `name="Name"` and refills the value. The degree level is a `<select>` with only the allowed values. `type="number" min max` and `required` give a first check in the browser, but C# still checks, because browser checks can be skipped.

### AddCourse
Same pattern. Checks: code required (at most 20 characters), title required (at most 150), credit hours 1–30, level 1–10, program must exist. Calls `AddCourse` with `@code, @title, @credit_hours, @level, @program_id`. Success message: `COURSE ADDED SUCCESSFULLY`.

### Add partner university (the existing PartnerUniversitiesController)
Already built by the team. I only added the admin role check at the top of the GET and POST actions, and the link in the Admin menu.

---

## 4. Component 1 — StudentProfileController (Student)

**Key idea:** the student id is **always** `CurrentUser.PersonId(HttpContext)`, never a form field. A student therefore cannot see or change another student's data.

### ViewMyProfile (function `ViewMyProfile(@person_id)`)
- `_db.Database.SqlQuery<MyProfileResult>($"SELECT * FROM dbo.ViewMyProfile({studentId})").AsEnumerable().FirstOrDefault()` returns one row or null. `AsEnumerable()` makes EF run the SQL as written, and `FirstOrDefault` then runs in C#.
- If null, show an error telling the user to choose their role again.
- **View**: `@model MyProfileResult?`. Two Bootstrap cards: personal data, and studies (program, department, faculty, semester, GPA, language, CV). Buttons link to the other student pages.

### UpdateStudentProfile (procedure `UpdateStudentProfile`)
- GET: `_db.Students.Find(studentId)` loads the current values into the form.
- POST `(Student student)`: semester 1–14 (also checked by the procedure), language level one of `A1…C2`, CV at most 300 characters (the procedure parameter size).
- An empty CV box is sent as `null`. The procedure uses `ISNULL(@cv, cv)`, so null means "keep the old CV".
- After saving, it reloads the student from the database (`AsNoTracking`), so the form shows what is really stored.
- **View**: semester dropdown `Enumerable.Range(1, 14)`, language dropdown from `LanguageLevels`, and a text box for the CV link.

### AddCompletedCourse / AddMySkill (procedures with the same names)
- POST `(int? courseId)` / `(int? skillId)`: if nothing was chosen, show an error. Otherwise call the procedure with `@student_id` from the Session.
- The procedure itself refuses duplicates: "This course is already recorded as completed" / "You already have this skill recorded". We show that message and add "Choose a course/skill that is not already in your list below."
- Helpers `LoadCompletedCourses()` / `LoadMySkills()` fill the dropdown and return **the student's current list**, which is the page model. It uses EF navigation `Student.Courses` / `Student.Skills`, the many-to-many tables `Completed_Course` / `Student_Skill`.
- **Views**: `@model List<Course>` / `@model List<Skill>`. A form with one dropdown, and the table or list of what the student already has, so they see the result immediately.

---

## 5. Component 2 — AgreementsController (Cooperation Coordinator)

The coordinator id is always taken from the Session.

### CreateMobilityAgreement (procedure)
- **Model**: `MobilityAgreement`, whose navigation property `Agreement` is the `CooperationAgreement` part. The view uses `asp-for="Agreement.Title"`, so the input is named `Agreement.Title` and model binding fills `mobility.Agreement.Title`. One model covers both tables, just as the procedure fills both tables.
- **Checks**: title required (at most 200 characters); the partner university must be in `Partner_University`; both dates required; end date on or after start date; seat quota 1–1000 (the procedure needs it above 0); text lengths match the procedure (500/500/500/300).
- Dates: the model uses `DateOnly`, so `?.ToDateTime(TimeOnly.MinValue)` converts them to `DateTime`, which SQL `DATE` parameters accept.
- Success message: `Mobility agreement created successfully. ID: 7`. The new agreement gets status `Active` inside the procedure.

### UpdateAgreementStatus (procedure)
- Model: `List<CooperationAgreement>`, **only the agreements I coordinate** (`Where(a => a.CoordinatorId == coordinatorId)`), shown as a table with coloured status badges.
- The dropdown is built in the controller (`ViewBag.AgreementList`). Status is a dropdown limited to `Active, Expired, Terminated`, the same values as the SQL CHECK constraint and the procedure.
- POST checks: an agreement was chosen; **it belongs to me** (the procedure does not check this, so C# does); the status is in the allowed list.
- The GET takes an optional `agreementId`, so the "Change status" button on the Expiring page opens this page with that agreement already selected.

### GetExpiringAgreements (function)
- The search form uses `method="get"`, so the URL becomes `?daysAhead=60`. That is a search, not a change, so GET is right.
- `Request.Query.ContainsKey("daysAhead")` tells a first visit (show only the form) apart from a search.
- Days must be 1–3650. The function returns **all** agreements, because it has no coordinator parameter. We mark mine with a "Change status" button (`ViewBag.MyAgreementIds`).
- No rows shows a blue message: "Try a larger number of days."

### ViewPartnerHistory (function)
- Dropdown of partner universities. The GET form sends `?partnerUniId=2`.
- The function returns one list of agreements, opportunities, professor visits and research projects (a `UNION ALL` in SQL). The view shows the record type as a badge.

---

## 6. Component 2 — ProfessorVisitsController

### ScheduleProfessorVisit (coordinator, procedure)
- Dropdowns: **my** agreements (with partner name), all partner professors **with their university in brackets**, and faculties.
- C# checks: the agreement is mine; the professor and faculty exist; dates via `CheckVisitDates` (both required, start not in the past, end on or after start); purpose required; texts at most 300 characters.
- The check that the professor belongs to the agreement's partner university is done **by the procedure**. When it fails, we show its message "The professor does not belong to the partner university of this agreement" and add a hint on how to fix it.
- Success message: `PROFESSOR VISIT SCHEDULED SUCCESSFULLY`. The visit gets status `Scheduled`.

### AddAgendaItem (coordinator, procedure)
- Step 1 is a **GET** form, "Open visit", listing only visits where `CoordinatorId == me`. Opening a visit shows its current agenda, loaded with the function `ViewVisitAgenda`.
- Step 2 is the **POST** form, with the visit id in a hidden input.
- The procedure `AddAgendaItem` does **not** check anything, so C# checks: the visit is mine; the activity type is in the list; the title is required (at most 200 characters); the date/time is given and **falls inside the visit's dates**; location and audience at most 100 characters.
- The procedure picks the next sequence number itself and prints `AGENDA ITEM ADDED SUCCESSFULLY. SEQ NO: n`.

### RequestVisit (partner professor, procedure)
- The agreement dropdown shows only **Active agreements of my own university**: professor → partner department → partner university. `LoadRequestDropdowns()` returns their ids, so the POST can refuse any other id.
- Same date checks as scheduling; purpose required.
- The procedure copies the coordinator from the agreement, sets status `Requested` and prints `Visit requested successfully. Visit ID: n`.

### ViewVisitAgenda (partner professor, function)
- The dropdown lists **only my visits** (`PartnerProfId == me`). Choosing one sends a GET search, `?visitId=1`.
- The chosen id is checked against my visits before calling the function. Another professor's visit gives an error.
- The agenda is shown with the shared partial `_AgendaTable.cshtml`. The coordinator's AddAgendaItem page uses the same partial.

---

## 7. Requirement checklist (spec, Milestone 3)

| Requirement | Where it is satisfied | Tested |
|---|---|---|
| C1 a. Admin adds a degree program to a department | AcademicCatalogue/AddProgram | ✅ Program 4 inserted; bad credit hours or degree level rejected |
| C1 b. Admin adds a course to a program | AcademicCatalogue/AddCourse | ✅ Course 5 inserted; level 11 and missing program rejected |
| C1 c. Admin adds a partner university | PartnerUniversities/Create (+ role check) | ✅ role-blocked for others; opens for admin |
| C1 Student a. View profile with program, department, faculty | StudentProfile/ViewMyProfile | ✅ shows Cybersecurity / Computer Science / Engineering and Informatics |
| C1 Student b. Update semester, language level, CV | StudentProfile/UpdateStudentProfile | ✅ 6→7, B1→C1, CV kept when blank / replaced when typed |
| C1 Student c. Record completed courses | StudentProfile/AddCompletedCourse | ✅ (2,2) inserted; duplicate shows procedure message |
| C1 Student d. Record skills | StudentProfile/AddMySkill | ✅ (2,1) inserted; duplicate shows procedure message |
| C2 a. Coordinator creates a mobility agreement | Agreements/CreateMobilityAgreement | ✅ Agreement 7 + Mobility_Agreement row; date/quota errors |
| C2 b. Update agreement status | Agreements/UpdateAgreementStatus | ✅ 6 → Terminated; someone else's agreement / bad status refused |
| C2 c. Agreements expiring within N days | Agreements/GetExpiringAgreements | ✅ 60 days finds #7; 10 days shows info; 0 days rejected |
| C2 d. Complete history with a partner | Agreements/ViewPartnerHistory | ✅ 18 rows for Berlin (same count as running the function in SQL) |
| C2 Visits a. Coordinator schedules a visit | ProfessorVisits/ScheduleProfessorVisit | ✅ Visit 5 inserted; past date / foreign professor (procedure message) refused |
| C2 Visits b. Coordinator adds agenda activities | ProfessorVisits/AddAgendaItem | ✅ 2 items, seq 1 and 2; outside dates / other's visit refused |
| C2 Visits c. Partner professor requests a visit | ProfessorVisits/RequestVisit | ✅ Visit 6 `Requested`; foreign agreement / bad dates refused |
| C2 Visits d. Partner professor views agenda of own visits | ProfessorVisits/ViewVisitAgenda | ✅ own visit shows agenda; another professor's visit refused |
| Note a. Success/failure shown, with reason and fix | `_Messages` partial + a fix sentence in every error | ✅ |
| Note b. Correct broken procedures | **Not done by choice**: gaps covered in C# instead (see Q10) | — |
| Note c. Navigation only by clicking | Navbar dropdowns, Home, buttons between pages | ✅ every page linked |
| Note d. Each role sees only its own pages and actions | `_RoleMenu` hides links + `CurrentUser.Is` in every action | ✅ GET and POST blocked for wrong roles |
| Note e. Only call Milestone 2 procedures/functions | No SQL objects created or changed | ✅ |
| Dropdowns instead of typed IDs; date inputs; fixed values | Every form | ✅ |

---

## 8. Questions an evaluator might ask (with answers)

1. **What happens when I click "Add program"?**
   The browser POSTs the form to `AcademicCatalogueController.AddProgram(Program program)`. Model binding fills `program` from the inputs. The action checks the role and validates the input, then calls the `AddProgram` procedure through `ProcRunner.Run`, which returns the PRINT message. The message is put in `ViewBag.Success` or `ViewBag.Error`, and the view is shown again.

2. **Your procedures never throw errors, so how do you know if they failed?**
   They PRINT a message. `ProcRunner` listens to the connection's `InfoMessage` event, which receives PRINT output, and returns the text. `ProcRunner.Succeeded` checks whether the text contains "success". Every success message in our procedures does.

3. **Why validate in C# if the procedure also validates?**
   To give clearer messages and catch problems the procedure does not check. For example, `AddAgendaItem` checks nothing, and `UpdateAgreementStatus` does not check ownership. It also avoids pointless database calls. We still show the procedure's own message whenever it is called.

4. **Why validate in C# when the HTML already has `required` and `min`/`max`?**
   Browser checks can be bypassed by editing the page or sending a request directly. The server must never trust the browser.

5. **How do you stop a student from editing another student's profile?**
   The student id is never taken from the form. It comes from `CurrentUser.PersonId(HttpContext)`, which is stored on the server in the Session.

6. **How is each role restricted?**
   In two ways. (1) `_RoleMenu.cshtml` shows only that role's links. (2) The first line of every GET and POST action checks the role. If someone types a URL directly, they are redirected to the role page with a message.

7. **What is Session, and why do you use it?**
   A small per-browser store on the server, identified by a cookie. It remembers the chosen role and person until the real login exists. Only `Helpers/CurrentUser.cs` reads it, so switching to the login means changing one file.

8. **How do you call a SQL function (not a procedure)?**
   `_db.Database.SqlQuery<MyProfileResult>($"SELECT * FROM dbo.ViewMyProfile({studentId})")`. EF turns `{studentId}` into a SQL parameter. Each returned row is mapped to the result class through the `[Column]` attributes.

9. **Is that string interpolation safe from SQL injection?**
   Yes. `SqlQuery` takes a `FormattableString`. EF does not paste the value into the SQL text; it sends it as `@p0`. Also, the value is an `int` taken from the Session or validated against our own lists.

10. **The spec says to fix wrong procedures. Did you?**
    No. My team decided not to change any SQL object in this milestone. I covered the gaps in C#: ownership checks for agreements and visits, agenda times limited to the visit dates, and empty-date checks before scheduling. Dropdowns also only offer valid choices.

11. **Why is there a `Models.Program` instead of `Program`?**
    `Program.cs` uses top-level statements, which create a class called `Program` in the global namespace. Inside the controllers, plain `Program` would mean that class, not our model. `Models.Program` names the model clearly.

12. **Why does CreateMobilityAgreement use `MobilityAgreement` as the model?**
    A mobility agreement is stored in two tables (`Cooperation_Agreement` and `Mobility_Agreement`). The scaffolded `MobilityAgreement` has an `Agreement` property for the first part, so one form and one model cover both tables. `asp-for="Agreement.Title"` binds into it.

13. **Why do search pages use GET and add pages use POST?**
    GET is for reading. The search values appear in the URL and the page can be refreshed safely. POST is for actions that change data, and refreshing a POST would warn before sending it again.

14. **How do you keep what the user typed after an error?**
    The POST action returns `View(program)` with the bound object. `asp-for` fills each input from the model. On success we return an empty model, so the form is cleared for the next entry.

15. **Where do dropdown options come from?**
    From the database with EF. For example, `new SelectList(_db.Departments..., "DeptId", "Text")` is stored in `ViewBag` and used with `asp-items` in the view. Fixed lists (degree levels, language levels, statuses, activity types) are `static readonly string[]` in the controller. Statuses match the SQL CHECK constraint.

# Study notes — Component 5 (Research, Notifications & Dashboards)

Same request flow as Components 1 and 2: **role check → C# validation → `ProcRunner.Run` (procedure) or `SqlQuery` (function) → message/table back in the view.**

## Which SQL object each page calls

| Requirement | Role | Controller action | SQL object |
|---|---|---|---|
| Create a research project (PI) | GIU Academic | `Research/CreateResearchProject` | procedure `CreateResearchProject` (also inserts the `Principal Investigator` row in `GIU_Participates`) |
| Join a project with a role | Partner Professor | `Research/JoinResearchProject` | procedure `JoinResearchProject` |
| View my projects | Partner Professor | `Research/ViewMyResearchProjects` | function `ViewMyResearchProjects(@partner_prof_id)` |
| Send a notification | System Admin | `Notifications/Send` | procedure `SendNotification` |
| View my notifications | everyone | `Notifications/Index` | function `ViewMyNotifications(@recipient_id, @unread_only)`, `GetUnreadCount` |
| Mark as read | everyone | `Notifications/MarkRead`, `MarkAllRead` | procedures `MarkNotificationRead`, `MarkAllNotificationsRead` |
| Partner dashboard | Cooperation Coordinator | `Dashboards/PartnerDashboard` | function `GetPartnerDashboard()` |
| Fill rate of open opportunities | Program Coordinator | `Dashboards/OpportunityFillRates` | function `GetOpportunityFillRates()` |

## Things worth knowing for the evaluation
- **Person id comes from the session**, never from a form (`CurrentUser.PersonId`), so nobody can create a project as, join as, or read the notifications of someone else. `MarkNotificationRead` also checks that the notification belongs to the caller.
- **Success detection.** `ProcRunner.Succeeded` looks for the word "success". `MarkNotificationRead` / `MarkAllNotificationsRead` print `NOTIFICATION MARKED AS READ` / `N NOTIFICATION(S) MARKED AS READ`, which have no such word, so `NotificationsController` checks for `MARKED AS READ` instead.
- **Post/Redirect/Get** for mark-as-read: the POST redirects back to the list, and the message travels in `TempData["Success"]` / `TempData["Error"]` (shown by `_Messages`).
- **Validation limits match the procedure parameters**: category ≤ 30 chars, urgency ≤ 20 (we offer Low/Medium/High), message ≤ 500, project title ≤ 200, description ≤ 1000, role ≤ 50.
- **Result classes** (`Models/Component5Results.cs`) map function columns with `[Column("...")]`. `ViewMyNotifications` has `ORDER BY` inside an inline function, which SQL Server does not guarantee, so the controller sorts again in C#.
- **Unread badge** in the navbar (`_RoleMenu.cshtml`) calls `GetUnreadCount` for the current person.
- **Roles added to the temporary Act-as page:** `GIU Academic` and `Program Coordinator` (both are `GIU_Academic` rows). When the real login is merged, only `CurrentUser` needs to supply these role names. The admin account has no `Person` row, so its inbox shows an explanatory message.

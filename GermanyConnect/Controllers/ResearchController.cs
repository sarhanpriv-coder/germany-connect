using GermanyConnect.Helpers;
using GermanyConnect.Models;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Rendering;
using Microsoft.EntityFrameworkCore;

namespace GermanyConnect.Controllers;

// Component 5 - Research Collaboration.
//  * GIU Academic     : create a research project (becomes its Principal Investigator)
//  * Partner Professor: join a project with a role, and view the projects they take part in
// The person id ALWAYS comes from the logged-in user, never from the form.
public class ResearchController : Controller
{
    private readonly AppDbContext _db;
    public ResearchController(AppDbContext db) { _db = db; }

    // Roles a partner professor can take (the column accepts any text up to 50 characters)
    public static readonly string[] ProjectRoles =
        { "Co-Investigator", "Researcher", "Advisor", "Consultant", "Collaborator" };

    // ---------- GIU Academic: create a research project (procedure CreateResearchProject) ----------

    [HttpGet]
    public IActionResult CreateResearchProject()
    {
        if (!CurrentUser.Is(HttpContext, CurrentUser.GiuAcademic)) return CurrentUser.Deny(this, CurrentUser.GiuAcademic);
        LoadResearchAgreements();
        LoadMyCreatedProjects();
        return View(new ResearchProject());
    }

    [HttpPost]
    public IActionResult CreateResearchProject(ResearchProject project)
    {
        if (!CurrentUser.Is(HttpContext, CurrentUser.GiuAcademic)) return CurrentUser.Deny(this, CurrentUser.GiuAcademic);
        int academicId = CurrentUser.PersonId(HttpContext)!.Value;

        string? error = null;
        if (string.IsNullOrWhiteSpace(project.Title))
            error = "The project title is required. Type a title.";
        else if (project.Title.Length > 200)
            error = "The title is too long. Use at most 200 characters.";
        else if (project.Description?.Length > 1000)
            error = "The description is too long. Use at most 1000 characters.";
        else if (project.StartDate == null || project.EndDate == null)
            error = "Both the start date and the end date are required.";
        else if (project.EndDate < project.StartDate)
            error = "The end date cannot be before the start date. Pick an end date on or after the start date.";
        else if (project.ResAgreementId != null && !_db.ResearchAgreements.Any(r => r.AgreementId == project.ResAgreementId))
            error = "That research agreement does not exist. Choose one from the list or leave it empty.";

        if (error != null)
        {
            ViewBag.Error = error;
            LoadResearchAgreements(project.ResAgreementId);
            LoadMyCreatedProjects();
            return View(project);
        }

        string message = ProcRunner.Run(_db, "CreateResearchProject",
            ProcRunner.P("@title", project.Title.Trim()),
            ProcRunner.P("@description", project.Description),
            ProcRunner.P("@start_date", project.StartDate?.ToDateTime(TimeOnly.MinValue)),
            ProcRunner.P("@end_date", project.EndDate?.ToDateTime(TimeOnly.MinValue)),
            ProcRunner.P("@res_agreement_id", project.ResAgreementId),
            ProcRunner.P("@academic_id", academicId));

        bool ok = ProcRunner.Succeeded(message);
        if (ok) ViewBag.Success = message + " You are registered as Principal Investigator.";
        else ViewBag.Error = message + ". Check the values below and submit again.";

        LoadResearchAgreements(ok ? null : project.ResAgreementId);
        LoadMyCreatedProjects();
        return View(ok ? new ResearchProject() : project);
    }

    // ---------- Partner Professor: join a project (procedure JoinResearchProject) ----------

    [HttpGet]
    public IActionResult JoinResearchProject(int? projectId)
    {
        if (!CurrentUser.Is(HttpContext, CurrentUser.Professor)) return CurrentUser.Deny(this, CurrentUser.Professor);
        LoadJoinableProjects(projectId);
        return View();
    }

    [HttpPost]
    public IActionResult JoinResearchProject(int? projectId, string? role)
    {
        if (!CurrentUser.Is(HttpContext, CurrentUser.Professor)) return CurrentUser.Deny(this, CurrentUser.Professor);
        int professorId = CurrentUser.PersonId(HttpContext)!.Value;

        string? error = null;
        if (projectId == null || !_db.ResearchProjects.Any(p => p.ProjectId == projectId))
            error = "Choose a research project from the list.";
        else if (string.IsNullOrWhiteSpace(role))
            error = "Choose your role in the project.";
        else if (role.Length > 50)
            error = "The role can have at most 50 characters.";
        else if (_db.PpParticipates.Any(p => p.PartnerProfId == professorId && p.ProjectId == projectId))
            error = "You already take part in this project. Choose a project you have not joined yet.";

        if (error != null)
        {
            ViewBag.Error = error;
            LoadJoinableProjects(projectId);
            return View();
        }

        string message = ProcRunner.Run(_db, "JoinResearchProject",
            ProcRunner.P("@partner_prof_id", professorId),
            ProcRunner.P("@project_id", projectId),
            ProcRunner.P("@role", role));

        bool ok = ProcRunner.Succeeded(message);
        if (ok) ViewBag.Success = message;
        else ViewBag.Error = message + ". Choose a project and a role and try again.";

        LoadJoinableProjects(ok ? null : projectId);
        return View();
    }

    // ---------- Partner Professor: projects I take part in (function ViewMyResearchProjects) ----------

    [HttpGet]
    public IActionResult ViewMyResearchProjects()
    {
        if (!CurrentUser.Is(HttpContext, CurrentUser.Professor)) return CurrentUser.Deny(this, CurrentUser.Professor);
        int professorId = CurrentUser.PersonId(HttpContext)!.Value;

        List<MyResearchProjectResult> rows = _db.Database
            .SqlQuery<MyResearchProjectResult>($"SELECT * FROM dbo.ViewMyResearchProjects({professorId})")
            .AsEnumerable().OrderBy(r => r.ProjectId).ToList();

        if (rows.Count == 0)
            ViewBag.Info = "You do not take part in any research project yet. Use \"Join a project\" to join one.";
        return View(rows);
    }

    // ---------- Helpers ----------

    // Research agreements (with their partner university) for the optional dropdown
    private void LoadResearchAgreements(int? selected = null)
    {
        var items = _db.ResearchAgreements
            .Select(r => new { r.AgreementId, r.Agreement.Title, Partner = r.Agreement.PartnerUni!.Uni.Name })
            .OrderBy(r => r.AgreementId).ToList()
            .Select(r => new { r.AgreementId, Text = $"#{r.AgreementId} {r.Title} ({r.Partner})" });
        ViewBag.ResearchAgreements = new SelectList(items, "AgreementId", "Text", selected);
    }

    // The projects this academic takes part in (shown under the form so the new one appears at once)
    private void LoadMyCreatedProjects()
    {
        int academicId = CurrentUser.PersonId(HttpContext)!.Value;
        ViewBag.MyProjects = _db.GiuParticipates
            .Where(g => g.AcademicId == academicId)
            .Include(g => g.Project)
            .OrderByDescending(g => g.ProjectId).ToList();
    }

    // Only projects the professor has NOT joined yet
    private void LoadJoinableProjects(int? selected = null)
    {
        int professorId = CurrentUser.PersonId(HttpContext)!.Value;
        var items = _db.ResearchProjects
            .Where(p => !p.PpParticipates.Any(x => x.PartnerProfId == professorId))
            .OrderBy(p => p.ProjectId)
            .Select(p => new { p.ProjectId, Text = "#" + p.ProjectId + " " + p.Title + " (" + p.Status + ")" }).ToList();
        ViewBag.Projects = new SelectList(items, "ProjectId", "Text", selected);
        ViewBag.ProjectCount = items.Count;
        ViewBag.Roles = new SelectList(ProjectRoles);
    }
}

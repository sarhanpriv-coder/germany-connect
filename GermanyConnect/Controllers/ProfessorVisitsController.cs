using GermanyConnect.Helpers;
using GermanyConnect.Models;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Rendering;
using Microsoft.EntityFrameworkCore;

namespace GermanyConnect.Controllers;

// Component 2 - Professor Visits.
// Coordinators: ScheduleProfessorVisit, AddAgendaItem.  Partner professors: RequestVisit, ViewVisitAgenda.
// The person id ALWAYS comes from the logged-in user, never from the form.
public class ProfessorVisitsController : Controller
{
    private readonly AppDbContext _db;
    public ProfessorVisitsController(AppDbContext db) { _db = db; }

    // Choices for the activity type dropdown
    public static readonly string[] ActivityTypes = { "Lecture", "Seminar", "Workshop", "Meeting", "Lab Visit", "Social Event" };

    // ---------- Coordinator: schedule a visit by a partner professor ----------

    [HttpGet]
    public IActionResult ScheduleProfessorVisit()
    {
        if (!CurrentUser.Is(HttpContext, CurrentUser.Coordinator)) return CurrentUser.Deny(this, CurrentUser.Coordinator);
        LoadScheduleDropdowns();
        return View(new ProfessorVisit());
    }

    [HttpPost]
    public IActionResult ScheduleProfessorVisit(ProfessorVisit visit)
    {
        if (!CurrentUser.Is(HttpContext, CurrentUser.Coordinator)) return CurrentUser.Deny(this, CurrentUser.Coordinator);
        int coordinatorId = CurrentUser.PersonId(HttpContext)!.Value;
        LoadScheduleDropdowns();

        string? dateError = CheckVisitDates(visit.StartDate, visit.EndDate);
        string? error = null;
        if (visit.AgreementId == null || !_db.CooperationAgreements.Any(a => a.AgreementId == visit.AgreementId && a.CoordinatorId == coordinatorId))
            error = "Choose one of the agreements you coordinate.";
        else if (visit.PartnerProfId == null || !_db.PartnerProfessors.Any(p => p.PersonId == visit.PartnerProfId))
            error = "Choose the visiting partner professor from the list.";
        else if (visit.HostFacultyId == null || !_db.Faculties.Any(f => f.FacultyId == visit.HostFacultyId))
            error = "Choose the GIU faculty that hosts the visit.";
        else if (dateError != null)
            error = dateError;
        else if (string.IsNullOrWhiteSpace(visit.Purpose))
            error = "The purpose of the visit is required.";
        else if (visit.Purpose.Length > 300 || visit.TravelArr?.Length > 300 || visit.AccommodationArr?.Length > 300)
            error = "Purpose, travel and accommodation can each have at most 300 characters.";

        if (error != null)
        {
            ViewBag.Error = error;
            return View(visit);
        }

        string message = ProcRunner.Run(_db, "ScheduleProfessorVisit",
            ProcRunner.P("@partner_prof_id", visit.PartnerProfId),
            ProcRunner.P("@host_faculty_id", visit.HostFacultyId),
            ProcRunner.P("@coordinator_id", coordinatorId),
            ProcRunner.P("@agreement_id", visit.AgreementId),
            ProcRunner.P("@start_date", visit.StartDate?.ToDateTime(TimeOnly.MinValue)),
            ProcRunner.P("@end_date", visit.EndDate?.ToDateTime(TimeOnly.MinValue)),
            ProcRunner.P("@purpose", visit.Purpose),
            ProcRunner.P("@travel_arr", visit.TravelArr),
            ProcRunner.P("@accommodation_arr", visit.AccommodationArr));

        if (ProcRunner.Succeeded(message))
        {
            ViewBag.Success = message + ". You can now add activities to its agenda.";
            return View(new ProfessorVisit());
        }
        // Tell the user how to fix the most common problem reported by the procedure
        string fix = message.Contains("does not belong")
            ? "Choose a professor from the same partner university as the agreement (shown in brackets in both lists)."
            : "Check the values above and submit again.";
        ViewBag.Error = message + ". " + fix;
        return View(visit);
    }

    // ---------- Coordinator: add an activity to a visit's agenda ----------

    [HttpGet]
    public IActionResult AddAgendaItem(int? visitId)
    {
        if (!CurrentUser.Is(HttpContext, CurrentUser.Coordinator)) return CurrentUser.Deny(this, CurrentUser.Coordinator);
        LoadMyCoordinatedVisits(visitId);
        LoadAgenda(visitId);
        return View(new AgendaItem { VisitId = visitId ?? 0 });
    }

    [HttpPost]
    public IActionResult AddAgendaItem(AgendaItem item)
    {
        if (!CurrentUser.Is(HttpContext, CurrentUser.Coordinator)) return CurrentUser.Deny(this, CurrentUser.Coordinator);
        int coordinatorId = CurrentUser.PersonId(HttpContext)!.Value;
        LoadMyCoordinatedVisits(item.VisitId);

        // The procedure itself does not check the visit, so we check it here
        ProfessorVisit? visit = _db.ProfessorVisits.FirstOrDefault(v => v.VisitId == item.VisitId && v.CoordinatorId == coordinatorId);

        string? error = null;
        if (visit == null)
            error = "Choose one of the visits you coordinate.";
        else if (!ActivityTypes.Contains(item.ActivityType))
            error = "Choose an activity type from the list.";
        else if (string.IsNullOrWhiteSpace(item.Title))
            error = "The activity title is required.";
        else if (item.Title.Length > 200)
            error = "The title is too long. Use at most 200 characters.";
        else if (item.DateTime == null)
            error = "Choose the date and time of the activity.";
        else if (visit.StartDate != null && visit.EndDate != null &&
                 (DateOnly.FromDateTime(item.DateTime.Value) < visit.StartDate || DateOnly.FromDateTime(item.DateTime.Value) > visit.EndDate))
            error = $"The activity must take place during the visit ({visit.StartDate:yyyy-MM-dd} to {visit.EndDate:yyyy-MM-dd}). Pick a date in that range.";
        else if (item.Location?.Length > 100 || item.Audience?.Length > 100)
            error = "Location and audience can each have at most 100 characters.";

        if (error != null)
        {
            ViewBag.Error = error;
            LoadAgenda(item.VisitId);
            return View(item);
        }

        string message = ProcRunner.Run(_db, "AddAgendaItem",
            ProcRunner.P("@visit_id", item.VisitId),
            ProcRunner.P("@activity_type", item.ActivityType),
            ProcRunner.P("@title", item.Title),
            ProcRunner.P("@date_time", item.DateTime),
            ProcRunner.P("@location", item.Location),
            ProcRunner.P("@audience", item.Audience));

        LoadAgenda(item.VisitId);
        if (ProcRunner.Succeeded(message))
        {
            ViewBag.Success = message;
            return View(new AgendaItem { VisitId = item.VisitId });   // same visit, empty fields
        }
        ViewBag.Error = message + ". Check the values above and submit again.";
        return View(item);
    }

    // ---------- Partner professor: request a visit to GIU ----------

    [HttpGet]
    public IActionResult RequestVisit()
    {
        if (!CurrentUser.Is(HttpContext, CurrentUser.Professor)) return CurrentUser.Deny(this, CurrentUser.Professor);
        LoadRequestDropdowns();
        return View(new ProfessorVisit());
    }

    [HttpPost]
    public IActionResult RequestVisit(ProfessorVisit visit)
    {
        if (!CurrentUser.Is(HttpContext, CurrentUser.Professor)) return CurrentUser.Deny(this, CurrentUser.Professor);
        int professorId = CurrentUser.PersonId(HttpContext)!.Value;
        List<int> myAgreementIds = LoadRequestDropdowns();

        string? dateError = CheckVisitDates(visit.StartDate, visit.EndDate);
        string? error = null;
        if (visit.AgreementId == null || !myAgreementIds.Contains(visit.AgreementId.Value))
            error = "Choose one of your university's agreements from the list.";
        else if (visit.HostFacultyId == null || !_db.Faculties.Any(f => f.FacultyId == visit.HostFacultyId))
            error = "Choose the GIU faculty you would like to visit.";
        else if (dateError != null)
            error = dateError;
        else if (string.IsNullOrWhiteSpace(visit.Purpose))
            error = "Please describe the purpose of your visit.";
        else if (visit.Purpose.Length > 300)
            error = "The purpose can have at most 300 characters.";

        if (error != null)
        {
            ViewBag.Error = error;
            return View(visit);
        }

        string message = ProcRunner.Run(_db, "RequestVisit",
            ProcRunner.P("@partner_prof_id", professorId),
            ProcRunner.P("@agreement_id", visit.AgreementId),
            ProcRunner.P("@host_faculty_id", visit.HostFacultyId),
            ProcRunner.P("@start_date", visit.StartDate?.ToDateTime(TimeOnly.MinValue)),
            ProcRunner.P("@end_date", visit.EndDate?.ToDateTime(TimeOnly.MinValue)),
            ProcRunner.P("@purpose", visit.Purpose));

        if (ProcRunner.Succeeded(message))
        {
            ViewBag.Success = message + ". The agreement's coordinator will plan the agenda.";
            return View(new ProfessorVisit());
        }
        ViewBag.Error = message + ". Check the values above and submit again.";
        return View(visit);
    }

    // ---------- Partner professor: view the agenda of my visits (SQL function ViewVisitAgenda) ----------

    [HttpGet]
    public IActionResult ViewVisitAgenda(int? visitId)
    {
        if (!CurrentUser.Is(HttpContext, CurrentUser.Professor)) return CurrentUser.Deny(this, CurrentUser.Professor);
        int professorId = CurrentUser.PersonId(HttpContext)!.Value;

        List<ProfessorVisit> myVisits = _db.ProfessorVisits.Where(v => v.PartnerProfId == professorId)
                                           .OrderBy(v => v.StartDate).ToList();
        ViewBag.Visits = new SelectList(
            myVisits.Select(v => new { v.VisitId, Text = $"#{v.VisitId}: {v.StartDate:yyyy-MM-dd} to {v.EndDate:yyyy-MM-dd} ({v.Status})" }),
            "VisitId", "Text", visitId);

        if (myVisits.Count == 0)
        {
            ViewBag.Info = "You have no visits yet. Use \"Request a visit\" in the menu first.";
            return View(new List<VisitAgendaResult>());
        }
        if (!Request.Query.ContainsKey("visitId")) return View(new List<VisitAgendaResult>());

        // Only the professor's own visits may be opened
        ProfessorVisit? visit = myVisits.FirstOrDefault(v => v.VisitId == visitId);
        if (visit == null)
        {
            ViewBag.Error = "Choose one of your own visits from the list, then click Show agenda.";
            return View(new List<VisitAgendaResult>());
        }

        ViewBag.Visit = visit;
        List<VisitAgendaResult> agenda = _db.Database
            .SqlQuery<VisitAgendaResult>($"SELECT * FROM dbo.ViewVisitAgenda({visitId})")
            .AsEnumerable().OrderBy(a => a.SeqNo).ToList();
        if (agenda.Count == 0)
            ViewBag.Info = "No activities have been planned for this visit yet. The coordinator will add them.";
        return View(agenda);
    }

    // ---------- Helpers ----------

    // Same date rules for scheduling and requesting a visit
    private static string? CheckVisitDates(DateOnly? start, DateOnly? end)
    {
        if (start == null || end == null)
            return "Both the start date and the end date are required.";
        if (start < DateOnly.FromDateTime(DateTime.Today))
            return "The start date cannot be in the past. Pick today or a later date.";
        if (end < start)
            return "The end date cannot be before the start date. Pick an end date on or after the start date.";
        return null;
    }

    private void LoadScheduleDropdowns()
    {
        int coordinatorId = CurrentUser.PersonId(HttpContext)!.Value;
        ViewBag.Agreements = new SelectList(
            _db.CooperationAgreements.Where(a => a.CoordinatorId == coordinatorId)
               .OrderBy(a => a.AgreementId)
               .Select(a => new { a.AgreementId, Text = "#" + a.AgreementId + " " + a.Title + " (" + a.PartnerUni!.Uni.Name + ")" }),
            "AgreementId", "Text");
        // Show each professor's university so the coordinator picks one from the agreement's partner
        ViewBag.Professors = new SelectList(
            _db.PartnerProfessors.Select(p => new { p.PersonId, Text = p.Person.FullName + " (" + p.Pdept!.PartnerUni!.Uni.Name + ")" })
               .OrderBy(p => p.Text), "PersonId", "Text");
        ViewBag.Faculties = new SelectList(_db.Faculties.OrderBy(f => f.Name), "FacultyId", "Name");
    }

    // Fills the agreement + faculty dropdowns for the professor; returns the allowed agreement ids
    private List<int> LoadRequestDropdowns()
    {
        int professorId = CurrentUser.PersonId(HttpContext)!.Value;
        int? myUniId = _db.PartnerProfessors.Where(p => p.PersonId == professorId)
                          .Select(p => p.Pdept!.PartnerUniId).FirstOrDefault();
        var agreements = _db.CooperationAgreements
            .Where(a => a.PartnerUniId == myUniId && a.Status == "Active")
            .OrderBy(a => a.AgreementId)
            .Select(a => new { a.AgreementId, Text = "#" + a.AgreementId + " " + a.Title }).ToList();
        ViewBag.Agreements = new SelectList(agreements, "AgreementId", "Text");
        ViewBag.Faculties = new SelectList(_db.Faculties.OrderBy(f => f.Name), "FacultyId", "Name");
        return agreements.Select(a => a.AgreementId).ToList();
    }

    private void LoadMyCoordinatedVisits(int? selected)
    {
        int coordinatorId = CurrentUser.PersonId(HttpContext)!.Value;
        ViewBag.Visits = new SelectList(
            _db.ProfessorVisits.Where(v => v.CoordinatorId == coordinatorId)
               .OrderBy(v => v.StartDate)
               .Select(v => new { v.VisitId, Text = "#" + v.VisitId + " " + v.PartnerProf!.Person.FullName + " (" + v.Status + ")" }),
            "VisitId", "Text", selected);
    }

    // The current agenda of the chosen visit, shown under the form (uses the same SQL function)
    private void LoadAgenda(int? visitId)
    {
        int coordinatorId = CurrentUser.PersonId(HttpContext)!.Value;
        if (visitId == null || !_db.ProfessorVisits.Any(v => v.VisitId == visitId && v.CoordinatorId == coordinatorId)) return;
        ViewBag.Agenda = _db.Database
            .SqlQuery<VisitAgendaResult>($"SELECT * FROM dbo.ViewVisitAgenda({visitId})")
            .AsEnumerable().OrderBy(a => a.SeqNo).ToList();
    }
}

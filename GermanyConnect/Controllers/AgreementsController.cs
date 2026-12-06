using GermanyConnect.Helpers;
using GermanyConnect.Models;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Rendering;
using Microsoft.EntityFrameworkCore;

namespace GermanyConnect.Controllers;

// Component 2 - Cooperation Agreements (Cooperation Coordinator only).
// The coordinator id ALWAYS comes from the logged-in user, never from the form.
public class AgreementsController : Controller
{
    private readonly AppDbContext _db;
    public AgreementsController(AppDbContext db) { _db = db; }

    // The only values the SQL CHECK constraint and UpdateAgreementStatus accept
    public static readonly string[] Statuses = { "Active", "Expired", "Terminated" };

    // ---------- Create a mobility agreement with a partner university ----------

    [HttpGet]
    public IActionResult CreateMobilityAgreement()
    {
        if (!CurrentUser.Is(HttpContext, CurrentUser.Coordinator)) return CurrentUser.Deny(this, CurrentUser.Coordinator);
        LoadPartnerUniversities();
        // The form edits a MobilityAgreement together with its CooperationAgreement part
        return View(new MobilityAgreement { Agreement = new CooperationAgreement() });
    }

    [HttpPost]
    public IActionResult CreateMobilityAgreement(MobilityAgreement mobility)
    {
        if (!CurrentUser.Is(HttpContext, CurrentUser.Coordinator)) return CurrentUser.Deny(this, CurrentUser.Coordinator);
        int coordinatorId = CurrentUser.PersonId(HttpContext)!.Value;
        LoadPartnerUniversities();

        CooperationAgreement a = mobility.Agreement ?? new CooperationAgreement();
        mobility.Agreement = a;

        string? error = null;
        if (string.IsNullOrWhiteSpace(a.Title))
            error = "The agreement title is required. Type a title.";
        else if (a.Title.Length > 200)
            error = "The title is too long. Use at most 200 characters.";
        else if (a.PartnerUniId == null || !_db.PartnerUniversities.Any(p => p.UniId == a.PartnerUniId))
            error = "Choose the partner university from the list.";
        else if (a.StartDate == null || a.EndDate == null)
            error = "Both the start date and the end date are required.";
        else if (a.EndDate < a.StartDate)
            error = "The end date cannot be before the start date. Pick an end date on or after the start date.";
        else if (mobility.SeatQuota == null || mobility.SeatQuota < 1 || mobility.SeatQuota > 1000)
            error = "The seat quota must be a number between 1 and 1000.";
        else if (a.Scope?.Length > 500 || mobility.ExchangeTerms?.Length > 500 || mobility.DoubleDegreeTerms?.Length > 500)
            error = "Scope, exchange terms and double-degree terms can each have at most 500 characters.";
        else if (mobility.TuitionArrangement?.Length > 300)
            error = "The tuition arrangement can have at most 300 characters.";

        if (error != null)
        {
            ViewBag.Error = error;
            return View(mobility);
        }

        string message = ProcRunner.Run(_db, "CreateMobilityAgreement",
            ProcRunner.P("@title", a.Title),
            ProcRunner.P("@scope", a.Scope),
            ProcRunner.P("@start_date", a.StartDate?.ToDateTime(TimeOnly.MinValue)),
            ProcRunner.P("@end_date", a.EndDate?.ToDateTime(TimeOnly.MinValue)),
            ProcRunner.P("@partner_uni_id", a.PartnerUniId),
            ProcRunner.P("@coordinator_id", coordinatorId),
            ProcRunner.P("@exchange_terms", mobility.ExchangeTerms),
            ProcRunner.P("@double_degree_terms", mobility.DoubleDegreeTerms),
            ProcRunner.P("@seat_quota", mobility.SeatQuota),
            ProcRunner.P("@tuition_arrangement", mobility.TuitionArrangement));

        if (ProcRunner.Succeeded(message))
        {
            ViewBag.Success = message;
            return View(new MobilityAgreement { Agreement = new CooperationAgreement() });
        }
        ViewBag.Error = message + ". Correct the values above and submit again.";
        return View(mobility);
    }

    // ---------- Update the status of one of my agreements ----------

    [HttpGet]
    public IActionResult UpdateAgreementStatus(int? agreementId)
    {
        if (!CurrentUser.Is(HttpContext, CurrentUser.Coordinator)) return CurrentUser.Deny(this, CurrentUser.Coordinator);
        ViewBag.SelectedId = agreementId;   // pre-select when coming from another page
        return View(LoadMyAgreements());
    }

    [HttpPost]
    public IActionResult UpdateAgreementStatus(int? agreementId, string? status)
    {
        if (!CurrentUser.Is(HttpContext, CurrentUser.Coordinator)) return CurrentUser.Deny(this, CurrentUser.Coordinator);
        int coordinatorId = CurrentUser.PersonId(HttpContext)!.Value;
        ViewBag.SelectedId = agreementId;

        string? error = null;
        if (agreementId == null)
            error = "Choose one of your agreements from the list.";
        else if (!_db.CooperationAgreements.Any(a => a.AgreementId == agreementId && a.CoordinatorId == coordinatorId))
            error = "You can only change agreements that you coordinate. Choose one from the list.";
        else if (!Statuses.Contains(status))
            error = "Choose a new status: Active, Expired or Terminated.";

        if (error != null)
        {
            ViewBag.Error = error;
            return View(LoadMyAgreements());
        }

        string message = ProcRunner.Run(_db, "UpdateAgreementStatus",
            ProcRunner.P("@agreement_id", agreementId),
            ProcRunner.P("@status", status));

        if (ProcRunner.Succeeded(message)) ViewBag.Success = message;
        else ViewBag.Error = message + ". Choose an agreement and a status from the lists and try again.";
        return View(LoadMyAgreements());
    }

    // ---------- Agreements expiring within N days (SQL function GetExpiringAgreements) ----------

    // The search form uses GET, so the number of days is in the link (?daysAhead=90)
    [HttpGet]
    public IActionResult GetExpiringAgreements(int? daysAhead)
    {
        if (!CurrentUser.Is(HttpContext, CurrentUser.Coordinator)) return CurrentUser.Deny(this, CurrentUser.Coordinator);
        int coordinatorId = CurrentUser.PersonId(HttpContext)!.Value;
        ViewBag.DaysAhead = daysAhead;

        // First visit: only show the form
        if (!Request.Query.ContainsKey("daysAhead")) return View(new List<ExpiringAgreementResult>());

        if (daysAhead == null || daysAhead < 1 || daysAhead > 3650)
        {
            ViewBag.Error = "Enter a number of days between 1 and 3650 (10 years), then click Search.";
            return View(new List<ExpiringAgreementResult>());
        }

        List<ExpiringAgreementResult> rows = _db.Database
            .SqlQuery<ExpiringAgreementResult>($"SELECT * FROM dbo.GetExpiringAgreements({daysAhead})")
            .AsEnumerable().OrderBy(r => r.EndDate).ToList();

        // Used by the view to mark which agreements are mine
        ViewBag.MyAgreementIds = _db.CooperationAgreements
            .Where(a => a.CoordinatorId == coordinatorId).Select(a => a.AgreementId).ToList();

        if (rows.Count == 0)
            ViewBag.Info = $"No agreement expires in the next {daysAhead} days. Try a larger number of days.";
        return View(rows);
    }

    // ---------- Complete cooperation history with a partner (SQL function ViewPartnerHistory) ----------

    [HttpGet]
    public IActionResult ViewPartnerHistory(int? partnerUniId)
    {
        if (!CurrentUser.Is(HttpContext, CurrentUser.Coordinator)) return CurrentUser.Deny(this, CurrentUser.Coordinator);
        LoadPartnerUniversities(partnerUniId);

        if (!Request.Query.ContainsKey("partnerUniId")) return View(new List<PartnerHistoryResult>());

        if (partnerUniId == null || !_db.PartnerUniversities.Any(p => p.UniId == partnerUniId))
        {
            ViewBag.Error = "Choose a partner university from the list, then click Show history.";
            return View(new List<PartnerHistoryResult>());
        }

        List<PartnerHistoryResult> rows = _db.Database
            .SqlQuery<PartnerHistoryResult>($"SELECT * FROM dbo.ViewPartnerHistory({partnerUniId})")
            .AsEnumerable().OrderBy(r => r.AgreementId).ThenBy(r => r.StartDate).ToList();

        ViewBag.PartnerName = _db.Universities.Where(u => u.UniId == partnerUniId).Select(u => u.Name).First();
        if (rows.Count == 0)
            ViewBag.Info = "This partner university has no agreements, opportunities, visits or projects yet.";
        return View(rows);
    }

    // ---------- Helpers ----------

    private void LoadPartnerUniversities(int? selected = null)
    {
        ViewBag.PartnerUniversities = new SelectList(
            _db.PartnerUniversities.Select(p => new { p.UniId, Text = p.Uni.Name + " (" + p.Uni.Country + ")" })
                                   .OrderBy(p => p.Text), "UniId", "Text", selected);
    }

    // My agreements = the page model of UpdateAgreementStatus (also fills its dropdown)
    private List<CooperationAgreement> LoadMyAgreements()
    {
        int coordinatorId = CurrentUser.PersonId(HttpContext)!.Value;
        List<CooperationAgreement> mine = _db.CooperationAgreements
                  .Include(a => a.PartnerUni!).ThenInclude(p => p.Uni)
                  .Where(a => a.CoordinatorId == coordinatorId)
                  .OrderBy(a => a.AgreementId).ToList();

        ViewBag.AgreementList = new SelectList(
            mine.Select(a => new { a.AgreementId, Text = $"#{a.AgreementId} {a.Title} ({a.Status})" }),
            "AgreementId", "Text", ViewBag.SelectedId as int?);
        return mine;
    }
}

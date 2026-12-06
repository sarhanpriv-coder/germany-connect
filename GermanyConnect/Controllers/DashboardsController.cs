using GermanyConnect.Helpers;
using GermanyConnect.Models;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace GermanyConnect.Controllers;

// Component 5 - Dashboards & Reporting (read-only pages built on SQL functions).
public class DashboardsController : Controller
{
    private readonly AppDbContext _db;
    public DashboardsController(AppDbContext db) { _db = db; }

    // Cooperation Coordinator: one row per partner university (function GetPartnerDashboard)
    [HttpGet]
    public IActionResult PartnerDashboard()
    {
        if (!CurrentUser.Is(HttpContext, CurrentUser.Coordinator)) return CurrentUser.Deny(this, CurrentUser.Coordinator);

        List<PartnerDashboardResult> rows = _db.Database
            .SqlQuery<PartnerDashboardResult>($"SELECT * FROM dbo.GetPartnerDashboard()")
            .AsEnumerable().OrderByDescending(r => r.AcceptedStudents).ThenBy(r => r.PartnerUniversity).ToList();

        if (rows.Count == 0)
            ViewBag.Info = "There are no partner universities yet. An admin can add one from the Academic Catalogue menu.";
        return View(rows);
    }

    // Program Coordinator: fill rate of every OPEN opportunity (function GetOpportunityFillRates)
    [HttpGet]
    public IActionResult OpportunityFillRates()
    {
        if (!CurrentUser.Is(HttpContext, CurrentUser.ProgramCoordinator)) return CurrentUser.Deny(this, CurrentUser.ProgramCoordinator);

        List<FillRateResult> rows = _db.Database
            .SqlQuery<FillRateResult>($"SELECT * FROM dbo.GetOpportunityFillRates()")
            .AsEnumerable().OrderByDescending(r => r.FillPercentage).ThenBy(r => r.Opportunity).ToList();

        if (rows.Count == 0)
            ViewBag.Info = "There are no open opportunities at the moment.";
        return View(rows);
    }
}

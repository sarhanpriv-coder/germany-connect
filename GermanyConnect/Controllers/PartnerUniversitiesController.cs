using GermanyConnect.Helpers;
using GermanyConnect.Models;
using Microsoft.AspNetCore.Mvc;

namespace GermanyConnect.Controllers;

public class PartnerUniversitiesController : Controller
{
    private readonly AppDbContext _db;
    public PartnerUniversitiesController(AppDbContext db) { _db = db; }

    // GET /PartnerUniversities/Create  -> show the empty form
    [HttpGet]
    public IActionResult Create()
    {
        // Only System Admins may add partner universities
        if (!CurrentUser.Is(HttpContext, CurrentUser.Admin)) return CurrentUser.Deny(this, CurrentUser.Admin);
        return View();
    }

    // POST /PartnerUniversities/Create -> the form was submitted
    [HttpPost]
    public IActionResult Create(string name, string? country, string? city,
                                string? description, string partnershipStatus, string? contactInfo)
    {
        if (!CurrentUser.Is(HttpContext, CurrentUser.Admin)) return CurrentUser.Deny(this, CurrentUser.Admin);

        if (string.IsNullOrWhiteSpace(name))
        {
            ViewBag.Error = "The university name is required. Enter a name and submit again.";
            return View();
        }

        string message = ProcRunner.Run(_db, "AddPartnerUniversity",
            ProcRunner.P("@name", name),
            ProcRunner.P("@country", country),
            ProcRunner.P("@city", city),
            ProcRunner.P("@description", description),
            ProcRunner.P("@partnership_status", partnershipStatus),
            ProcRunner.P("@contact_info", contactInfo));

        if (ProcRunner.Succeeded(message)) ViewBag.Success = message;
        else ViewBag.Error = message;
        return View();
    }
}

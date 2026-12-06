using GermanyConnect.Helpers;
using GermanyConnect.Models;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Rendering;

namespace GermanyConnect.Controllers;

// TEMPORARY until the teammate's login is ready:
// lets you pick a role and a person from the database to "act as".
public class ActAsController : Controller
{
    private readonly AppDbContext _db;
    public ActAsController(AppDbContext db) { _db = db; }

    // GET /ActAs -> show one card per role, each with the people who have that role
    [HttpGet]
    public IActionResult Index()
    {
        ViewBag.Students = new SelectList(
            _db.Students.Select(s => new { s.PersonId, Text = s.Person.FullName + " (" + s.StudentNo + ")" })
                        .OrderBy(s => s.Text), "PersonId", "Text");
        ViewBag.Coordinators = new SelectList(
            _db.GiuAcademics.Select(g => new { g.PersonId, Text = g.Person.FullName + " (" + g.AcademicRank + ")" })
                            .OrderBy(g => g.Text), "PersonId", "Text");
        ViewBag.Professors = new SelectList(
            _db.PartnerProfessors.Select(p => new { p.PersonId, Text = p.Person.FullName + " (" + p.Pdept!.PartnerUni!.Uni.Name + ")" })
                                 .OrderBy(p => p.Text), "PersonId", "Text");
        // (object) so MVC treats the role as the model, not as a view name
        return View((object?)CurrentUser.Role(HttpContext));
    }

    // POST /ActAs -> save the chosen role and person in Session
    [HttpPost]
    public IActionResult Index(string role, int? personId)
    {
        if (role == CurrentUser.Admin)
        {
            CurrentUser.SignIn(HttpContext, role, null, "Admin");
            return RedirectToAction("Index", "Home");
        }

        // Check that the person really has the chosen role
        bool hasRole = role switch
        {
            CurrentUser.Student => _db.Students.Any(s => s.PersonId == personId),
            CurrentUser.Coordinator => _db.GiuAcademics.Any(g => g.PersonId == personId),
            CurrentUser.GiuAcademic => _db.GiuAcademics.Any(g => g.PersonId == personId),
            CurrentUser.ProgramCoordinator => _db.GiuAcademics.Any(g => g.PersonId == personId),
            CurrentUser.Professor => _db.PartnerProfessors.Any(p => p.PersonId == personId),
            _ => false
        };
        if (personId == null || !hasRole)
        {
            TempData["Error"] = "Please choose a person from the list for that role, then click the button again.";
            return RedirectToAction("Index");
        }

        string name = _db.People.Where(p => p.PersonId == personId).Select(p => p.FullName).First();
        CurrentUser.SignIn(HttpContext, role, personId, name);
        return RedirectToAction("Index", "Home");
    }

    // POST /ActAs/Leave -> forget the role
    [HttpPost]
    public IActionResult Leave()
    {
        CurrentUser.SignOut(HttpContext);
        return RedirectToAction("Index");
    }
}

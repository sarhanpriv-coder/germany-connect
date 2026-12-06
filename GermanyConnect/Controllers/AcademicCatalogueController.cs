using GermanyConnect.Helpers;
using GermanyConnect.Models;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Rendering;

namespace GermanyConnect.Controllers;

// Component 1 - Academic Catalogue (System Admin only)
public class AcademicCatalogueController : Controller
{
    private readonly AppDbContext _db;
    public AcademicCatalogueController(AppDbContext db) { _db = db; }

    // Allowed values for the degree level dropdown
    public static readonly string[] DegreeLevels = { "Bachelor", "Master", "PhD" };

    // ---------- Add a degree program to a department ----------
    // (We write Models.Program because plain "Program" means the startup class in Program.cs.)

    // GET /AcademicCatalogue/AddProgram -> show the empty form
    [HttpGet]
    public IActionResult AddProgram()
    {
        if (!CurrentUser.Is(HttpContext, CurrentUser.Admin)) return CurrentUser.Deny(this, CurrentUser.Admin);
        LoadDepartments();
        return View(new Models.Program());
    }

    // POST /AcademicCatalogue/AddProgram -> the form was submitted
    [HttpPost]
    public IActionResult AddProgram(Models.Program program)
    {
        if (!CurrentUser.Is(HttpContext, CurrentUser.Admin)) return CurrentUser.Deny(this, CurrentUser.Admin);
        LoadDepartments();

        // 1) Check the input in C# first
        string? error = null;
        if (string.IsNullOrWhiteSpace(program.Name))
            error = "The program name is required. Type a name.";
        else if (program.Name.Length > 150)
            error = "The program name is too long. Use at most 150 characters.";
        else if (!DegreeLevels.Contains(program.DegreeLevel))
            error = "Choose a degree level from the list.";
        else if (program.TotalCreditHours == null || program.TotalCreditHours < 1 || program.TotalCreditHours > 400)
            error = "Total credit hours must be a number between 1 and 400.";
        else if (program.DeptId == null || !_db.Departments.Any(d => d.DeptId == program.DeptId))
            error = "Choose the department the program belongs to.";
        else if (program.Description?.Length > 500)
            error = "The description is too long. Use at most 500 characters.";

        if (error != null)
        {
            ViewBag.Error = error;
            return View(program);   // keep what the user typed
        }

        // 2) Call the stored procedure and show its own message
        string message = ProcRunner.Run(_db, "AddProgram",
            ProcRunner.P("@name", program.Name),
            ProcRunner.P("@degree_level", program.DegreeLevel),
            ProcRunner.P("@total_credit_hours", program.TotalCreditHours),
            ProcRunner.P("@description", program.Description),
            ProcRunner.P("@dept_id", program.DeptId));

        if (ProcRunner.Succeeded(message))
        {
            ViewBag.Success = message;
            return View(new Models.Program());   // empty form for the next program
        }
        ViewBag.Error = message + " Check the values above and submit again.";
        return View(program);
    }

    // ---------- Add a course to a program ----------

    // GET /AcademicCatalogue/AddCourse -> show the empty form
    [HttpGet]
    public IActionResult AddCourse()
    {
        if (!CurrentUser.Is(HttpContext, CurrentUser.Admin)) return CurrentUser.Deny(this, CurrentUser.Admin);
        LoadPrograms();
        return View(new Course());
    }

    // POST /AcademicCatalogue/AddCourse -> the form was submitted
    [HttpPost]
    public IActionResult AddCourse(Course course)
    {
        if (!CurrentUser.Is(HttpContext, CurrentUser.Admin)) return CurrentUser.Deny(this, CurrentUser.Admin);
        LoadPrograms();

        string? error = null;
        if (string.IsNullOrWhiteSpace(course.Code))
            error = "The course code is required (for example CS305).";
        else if (course.Code.Length > 20)
            error = "The course code is too long. Use at most 20 characters.";
        else if (string.IsNullOrWhiteSpace(course.Title))
            error = "The course title is required. Type a title.";
        else if (course.Title.Length > 150)
            error = "The course title is too long. Use at most 150 characters.";
        else if (course.CreditHours == null || course.CreditHours < 1 || course.CreditHours > 30)
            error = "Credit hours must be a number between 1 and 30.";
        else if (course.Level == null || course.Level < 1 || course.Level > 10)
            error = "Level must be a number between 1 and 10.";
        else if (course.ProgramId == null || !_db.Programs.Any(p => p.ProgramId == course.ProgramId))
            error = "Choose the program the course belongs to.";

        if (error != null)
        {
            ViewBag.Error = error;
            return View(course);
        }

        string message = ProcRunner.Run(_db, "AddCourse",
            ProcRunner.P("@code", course.Code),
            ProcRunner.P("@title", course.Title),
            ProcRunner.P("@credit_hours", course.CreditHours),
            ProcRunner.P("@level", course.Level),
            ProcRunner.P("@program_id", course.ProgramId));

        if (ProcRunner.Succeeded(message))
        {
            ViewBag.Success = message;
            return View(new Course());
        }
        ViewBag.Error = message + " Check the values above and submit again.";
        return View(course);
    }

    // ---------- Dropdown helpers ----------

    private void LoadDepartments()
    {
        ViewBag.Departments = new SelectList(
            _db.Departments.Select(d => new { d.DeptId, Text = d.Name + " (" + d.Faculty!.Name + ")" })
                           .OrderBy(d => d.Text), "DeptId", "Text");
    }

    private void LoadPrograms()
    {
        ViewBag.Programs = new SelectList(
            _db.Programs.Select(p => new { p.ProgramId, Text = p.Name + " (" + p.DegreeLevel + ")" })
                        .OrderBy(p => p.Text), "ProgramId", "Text");
    }
}

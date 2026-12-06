using GermanyConnect.Helpers;
using GermanyConnect.Models;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Rendering;
using Microsoft.EntityFrameworkCore;

namespace GermanyConnect.Controllers;

// Component 1 - Student Profiles (Student only).
// The student id ALWAYS comes from the logged-in user, never from the form,
// so a student can only see and change their own profile.
public class StudentProfileController : Controller
{
    private readonly AppDbContext _db;
    public StudentProfileController(AppDbContext db) { _db = db; }

    // Allowed language levels (CEFR scale)
    public static readonly string[] LanguageLevels = { "A1", "A2", "B1", "B2", "C1", "C2" };

    // ---------- View my profile (SQL function ViewMyProfile) ----------

    [HttpGet]
    public IActionResult ViewMyProfile()
    {
        if (!CurrentUser.Is(HttpContext, CurrentUser.Student)) return CurrentUser.Deny(this, CurrentUser.Student);
        int studentId = CurrentUser.PersonId(HttpContext)!.Value;

        // Call the function; {studentId} is sent as a SQL parameter (safe from SQL injection)
        MyProfileResult? profile = _db.Database
            .SqlQuery<MyProfileResult>($"SELECT * FROM dbo.ViewMyProfile({studentId})")
            .AsEnumerable().FirstOrDefault();

        if (profile == null)
            ViewBag.Error = "No student profile was found for your account. Choose your role again from the top-right menu.";
        return View(profile);
    }

    // ---------- Update semester, language level and CV ----------

    [HttpGet]
    public IActionResult UpdateStudentProfile()
    {
        if (!CurrentUser.Is(HttpContext, CurrentUser.Student)) return CurrentUser.Deny(this, CurrentUser.Student);
        int studentId = CurrentUser.PersonId(HttpContext)!.Value;

        // Fill the form with the current values
        Student? student = _db.Students.Find(studentId);
        return View(student);
    }

    [HttpPost]
    public IActionResult UpdateStudentProfile(Student student)
    {
        if (!CurrentUser.Is(HttpContext, CurrentUser.Student)) return CurrentUser.Deny(this, CurrentUser.Student);
        int studentId = CurrentUser.PersonId(HttpContext)!.Value;

        string? error = null;
        if (student.CurrentSemester == null || student.CurrentSemester < 1 || student.CurrentSemester > 14)
            error = "Choose your current semester (1 to 14).";
        else if (!LanguageLevels.Contains(student.LanguageLevel))
            error = "Choose your language level from the list (A1 to C2).";
        else if (student.Cv?.Length > 300)
            error = "The CV link is too long. Use at most 300 characters.";

        if (error != null)
        {
            ViewBag.Error = error;
            return View(student);
        }

        // An empty CV box is sent as NULL, which tells the procedure to keep the old CV
        string message = ProcRunner.Run(_db, "UpdateStudentProfile",
            ProcRunner.P("@person_id", studentId),
            ProcRunner.P("@current_semester", student.CurrentSemester),
            ProcRunner.P("@language_level", student.LanguageLevel),
            ProcRunner.P("@cv", string.IsNullOrWhiteSpace(student.Cv) ? null : student.Cv));

        if (ProcRunner.Succeeded(message)) ViewBag.Success = message;
        else ViewBag.Error = message + " Correct the values above and save again.";
        return View(_db.Students.AsNoTracking().FirstOrDefault(s => s.PersonId == studentId) ?? student);
    }

    // ---------- Record a completed course ----------

    [HttpGet]
    public IActionResult AddCompletedCourse()
    {
        if (!CurrentUser.Is(HttpContext, CurrentUser.Student)) return CurrentUser.Deny(this, CurrentUser.Student);
        return View(LoadCompletedCourses());
    }

    [HttpPost]
    public IActionResult AddCompletedCourse(int? courseId)
    {
        if (!CurrentUser.Is(HttpContext, CurrentUser.Student)) return CurrentUser.Deny(this, CurrentUser.Student);
        int studentId = CurrentUser.PersonId(HttpContext)!.Value;

        if (courseId == null)
        {
            ViewBag.Error = "Choose a course from the list, then click the button.";
            return View(LoadCompletedCourses());
        }

        string message = ProcRunner.Run(_db, "AddCompletedCourse",
            ProcRunner.P("@student_id", studentId),
            ProcRunner.P("@course_id", courseId));

        if (ProcRunner.Succeeded(message)) ViewBag.Success = message;
        else ViewBag.Error = message + ". Choose a course that is not already in your list below.";
        return View(LoadCompletedCourses());
    }

    // ---------- Record a skill ----------

    [HttpGet]
    public IActionResult AddMySkill()
    {
        if (!CurrentUser.Is(HttpContext, CurrentUser.Student)) return CurrentUser.Deny(this, CurrentUser.Student);
        return View(LoadMySkills());
    }

    [HttpPost]
    public IActionResult AddMySkill(int? skillId)
    {
        if (!CurrentUser.Is(HttpContext, CurrentUser.Student)) return CurrentUser.Deny(this, CurrentUser.Student);
        int studentId = CurrentUser.PersonId(HttpContext)!.Value;

        if (skillId == null)
        {
            ViewBag.Error = "Choose a skill from the list, then click the button.";
            return View(LoadMySkills());
        }

        string message = ProcRunner.Run(_db, "AddMySkill",
            ProcRunner.P("@student_id", studentId),
            ProcRunner.P("@skill_id", skillId));

        if (ProcRunner.Succeeded(message)) ViewBag.Success = message;
        else ViewBag.Error = message + ". Choose a skill that is not already in your list below.";
        return View(LoadMySkills());
    }

    // ---------- Helpers: the dropdown + "what I already have" list ----------

    // Returns the student's completed courses (the page model) and fills the course dropdown
    private List<Course> LoadCompletedCourses()
    {
        int studentId = CurrentUser.PersonId(HttpContext)!.Value;
        ViewBag.Courses = new SelectList(
            _db.Courses.OrderBy(c => c.Code).Select(c => new { c.CourseId, Text = c.Code + " - " + c.Title }),
            "CourseId", "Text");
        return _db.Students.Where(s => s.PersonId == studentId)
                  .SelectMany(s => s.Courses).Include(c => c.Program)
                  .OrderBy(c => c.Code).ToList();
    }

    // Returns the student's skills (the page model) and fills the skill dropdown
    private List<Skill> LoadMySkills()
    {
        int studentId = CurrentUser.PersonId(HttpContext)!.Value;
        ViewBag.Skills = new SelectList(_db.Skills.OrderBy(s => s.Name), "SkillId", "Name");
        return _db.Students.Where(s => s.PersonId == studentId)
                  .SelectMany(s => s.Skills).OrderBy(s => s.Name).ToList();
    }
}

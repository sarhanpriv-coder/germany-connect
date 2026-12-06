using System.ComponentModel.DataAnnotations.Schema;

namespace GermanyConnect.Models;

// One row returned by the SQL function ViewMyProfile(@person_id).
// [Column("...")] tells EF which SQL column fills which property.
public class MyProfileResult
{
    [Column("person_id")] public int PersonId { get; set; }
    [Column("full_name")] public string FullName { get; set; } = "";
    [Column("email")] public string Email { get; set; } = "";
    [Column("phone")] public string? Phone { get; set; }
    [Column("account_status")] public string? AccountStatus { get; set; }
    [Column("student_no")] public string StudentNo { get; set; } = "";
    [Column("current_semester")] public int? CurrentSemester { get; set; }
    [Column("gpa")] public decimal? Gpa { get; set; }
    [Column("language_level")] public string? LanguageLevel { get; set; }
    [Column("cv")] public string? Cv { get; set; }
    [Column("program")] public string? Program { get; set; }
    [Column("department")] public string? Department { get; set; }
    [Column("faculty")] public string? Faculty { get; set; }
}

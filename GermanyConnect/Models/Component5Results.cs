using System.ComponentModel.DataAnnotations.Schema;

namespace GermanyConnect.Models;

// Component 5 - one class per SQL function whose rows we show.
// [Column("...")] tells EF which SQL column fills which C# property.

// One row of ViewMyNotifications(@recipient_id, @unread_only)
public class NotificationResult
{
    [Column("notif_id")] public int NotifId { get; set; }
    [Column("message")] public string Message { get; set; } = "";
    [Column("timestamp")] public DateTime? Timestamp { get; set; }
    [Column("category")] public string? Category { get; set; }
    [Column("urgency")] public string? Urgency { get; set; }
    [Column("read_status")] public bool? ReadStatus { get; set; }
}

// One row of ViewMyResearchProjects(@partner_prof_id)
public class MyResearchProjectResult
{
    [Column("project_id")] public int ProjectId { get; set; }
    [Column("project")] public string Project { get; set; } = "";
    [Column("my_role")] public string? MyRole { get; set; }
    [Column("status")] public string? Status { get; set; }
    [Column("research_areas")] public string? ResearchAreas { get; set; }
    [Column("number_of_outputs")] public int NumberOfOutputs { get; set; }
}

// One row of GetPartnerDashboard()
public class PartnerDashboardResult
{
    [Column("uni_id")] public int UniId { get; set; }
    [Column("partner_university")] public string PartnerUniversity { get; set; } = "";
    [Column("active_agreements")] public int ActiveAgreements { get; set; }
    [Column("opportunities")] public int Opportunities { get; set; }
    [Column("accepted_students")] public int AcceptedStudents { get; set; }
    [Column("visits")] public int Visits { get; set; }
    [Column("research_projects")] public int ResearchProjects { get; set; }
}

// One row of GetOpportunityFillRates()
public class FillRateResult
{
    [Column("Opportunity")] public string Opportunity { get; set; } = "";
    [Column("Type")] public string? Type { get; set; }
    [Column("Capacity")] public int? Capacity { get; set; }
    [Column("AcceptedApplicationCount")] public int AcceptedApplicationCount { get; set; }
    [Column("FillPercentage")] public decimal FillPercentage { get; set; }
}

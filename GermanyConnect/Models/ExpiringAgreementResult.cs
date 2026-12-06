using System.ComponentModel.DataAnnotations.Schema;

namespace GermanyConnect.Models;

// One row returned by the SQL function GetExpiringAgreements(@days_ahead).
public class ExpiringAgreementResult
{
    [Column("agreement_id")] public int AgreementId { get; set; }
    [Column("agreement")] public string Agreement { get; set; } = "";
    [Column("partner_university")] public string PartnerUniversity { get; set; } = "";
    [Column("agreement_type")] public string? AgreementType { get; set; }
    [Column("end_date")] public DateOnly? EndDate { get; set; }
    [Column("days_remaining")] public int? DaysRemaining { get; set; }
}

using System.ComponentModel.DataAnnotations.Schema;

namespace GermanyConnect.Models;

// One row returned by the SQL function ViewPartnerHistory(@partner_uni_id).
// A row can be an agreement, an opportunity, a professor visit or a research project.
public class PartnerHistoryResult
{
    [Column("agreement_id")] public int AgreementId { get; set; }
    [Column("record_type")] public string RecordType { get; set; } = "";
    [Column("record_id")] public int RecordId { get; set; }
    [Column("title")] public string? Title { get; set; }
    [Column("start_date")] public DateOnly? StartDate { get; set; }
    [Column("end_date")] public DateOnly? EndDate { get; set; }
    [Column("status")] public string? Status { get; set; }
}

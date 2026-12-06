using System.ComponentModel.DataAnnotations.Schema;

namespace GermanyConnect.Models;

// One row returned by the SQL function ViewVisitAgenda(@visit_id).
public class VisitAgendaResult
{
    [Column("seq_no")] public int SeqNo { get; set; }
    [Column("activity_type")] public string? ActivityType { get; set; }
    [Column("title")] public string? Title { get; set; }
    [Column("date_time")] public DateTime? DateTime { get; set; }
    [Column("location")] public string? Location { get; set; }
    [Column("audience")] public string? Audience { get; set; }
}

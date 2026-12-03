using System;
using System.Collections.Generic;

namespace GermanyConnect.Models;

public partial class Interviewer
{
    public int InterviewerId { get; set; }

    public string? Role { get; set; }

    public int? PersonId { get; set; }

    public virtual Person? Person { get; set; }

    public virtual ICollection<Interview> Interviews { get; set; } = new List<Interview>();
}

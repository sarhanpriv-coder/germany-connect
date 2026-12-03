using System;
using System.Collections.Generic;

namespace GermanyConnect.Models;

public partial class VisitOutcome
{
    public int VisitId { get; set; }

    public string Outcome { get; set; } = null!;

    public virtual ProfessorVisit Visit { get; set; } = null!;
}

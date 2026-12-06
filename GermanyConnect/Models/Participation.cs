using System;
using System.Collections.Generic;

namespace GermanyConnect.Models;

public partial class Participation
{
    public int PartId { get; set; }

    public string? Status { get; set; }

    public DateOnly? StartDate { get; set; }

    public DateOnly? EndDate { get; set; }

    public int? AppId { get; set; }

    public virtual Application? App { get; set; }

    public virtual Mobility? Mobility { get; set; }

    public virtual ProgramParticipation? ProgramParticipation { get; set; }
}

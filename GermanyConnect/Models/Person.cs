using System;
using System.Collections.Generic;

namespace GermanyConnect.Models;

public partial class Person
{
    public int PersonId { get; set; }

    public string FullName { get; set; } = null!;

    public string Email { get; set; } = null!;

    public string? Phone { get; set; }

    public string? AccountStatus { get; set; }

    public virtual CompanyRep? CompanyRep { get; set; }

    public virtual GiuAcademic? GiuAcademic { get; set; }

    public virtual ICollection<Interviewer> Interviewers { get; set; } = new List<Interviewer>();

    public virtual ICollection<Notification> Notifications { get; set; } = new List<Notification>();

    public virtual PartnerProfessor? PartnerProfessor { get; set; }

    public virtual Student? Student { get; set; }

    public virtual TopicProvider? TopicProvider { get; set; }
}

using System;
using System.Collections.Generic;

namespace GermanyConnect.Models;

public partial class OppLanguageReq
{
    public int OppId { get; set; }

    public string LanguageReq { get; set; } = null!;

    public virtual Opportunity Opp { get; set; } = null!;
}

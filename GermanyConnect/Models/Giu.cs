using System;
using System.Collections.Generic;

namespace GermanyConnect.Models;

public partial class Giu
{
    public int UniId { get; set; }

    public virtual University Uni { get; set; } = null!;
}

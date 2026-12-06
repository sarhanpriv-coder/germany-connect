using Microsoft.AspNetCore.Mvc;

namespace GermanyConnect.Helpers;

// The ONE place that knows who is using the site.
// For now the role and person come from the "Act as" page (saved in Session).
// When the real login is ready, only this file has to read from the login instead.
public static class CurrentUser
{
    // The four roles used by Component 1 and Component 2
    public const string Admin = "System Admin";
    public const string Student = "Student";
    public const string Coordinator = "Cooperation Coordinator";
    public const string Professor = "Partner Professor";
    // Added for Component 5 (both are GIU academics in the database)
    public const string GiuAcademic = "GIU Academic";
    public const string ProgramCoordinator = "Program Coordinator";

    public static string? Role(HttpContext http) => http.Session.GetString("Role");
    public static int? PersonId(HttpContext http) => http.Session.GetInt32("PersonId");
    public static string? Name(HttpContext http) => http.Session.GetString("Name");

    public static bool Is(HttpContext http, string role) => Role(http) == role;

    public static void SignIn(HttpContext http, string role, int? personId, string name)
    {
        http.Session.SetString("Role", role);
        http.Session.SetString("Name", name);
        if (personId != null) http.Session.SetInt32("PersonId", personId.Value);
        else http.Session.Remove("PersonId");
    }

    public static void SignOut(HttpContext http) => http.Session.Clear();

    // Used when someone opens a page that is not for their role:
    // send them to the role page with a message saying what to do.
    public static IActionResult Deny(Controller controller, string neededRole)
    {
        controller.TempData["Error"] = $"That page is only for the role \"{neededRole}\". " +
                                       $"Choose \"{neededRole}\" below to continue.";
        return controller.RedirectToAction("Index", "ActAs");
    }
}

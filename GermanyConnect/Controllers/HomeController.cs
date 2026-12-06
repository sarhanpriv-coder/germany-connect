using System.Diagnostics;
using Microsoft.AspNetCore.Mvc;
using GermanyConnect.Models;

namespace GermanyConnect.Controllers;

public class HomeController : Controller
{
    public IActionResult Index()
    {
        // (object) so MVC treats the role as the model, not as a view name
        return View((object?)GermanyConnect.Helpers.CurrentUser.Role(HttpContext));
    }

    public IActionResult Privacy()
    {
        return View();
    }

    [ResponseCache(Duration = 0, Location = ResponseCacheLocation.None, NoStore = true)]
    public IActionResult Error()
    {
        return View(new ErrorViewModel { RequestId = Activity.Current?.Id ?? HttpContext.TraceIdentifier });
    }
}

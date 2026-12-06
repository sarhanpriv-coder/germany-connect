using GermanyConnect.Helpers;
using GermanyConnect.Models;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Rendering;
using Microsoft.EntityFrameworkCore;

namespace GermanyConnect.Controllers;

// Component 5 - Notifications.
//  * System Admin : send a notification to any person (procedure SendNotification)
//  * Every user   : view own notifications and mark them as read
//                   (function ViewMyNotifications, procedures MarkNotificationRead / MarkAllNotificationsRead)
public class NotificationsController : Controller
{
    private readonly AppDbContext _db;
    public NotificationsController(AppDbContext db) { _db = db; }

    // The procedure's parameters are varchar(30) and varchar(20)
    public static readonly string[] Categories =
        { "General", "Application", "Interview", "Deadline", "Agreement", "Research", "Account" };
    public static readonly string[] Urgencies = { "Low", "Medium", "High" };

    // ---------- System Admin: send a notification ----------

    [HttpGet]
    public IActionResult Send()
    {
        if (!CurrentUser.Is(HttpContext, CurrentUser.Admin)) return CurrentUser.Deny(this, CurrentUser.Admin);
        LoadSendLists();
        return View();
    }

    [HttpPost]
    public IActionResult Send(int? recipientId, string? message, string? category, string? urgency)
    {
        if (!CurrentUser.Is(HttpContext, CurrentUser.Admin)) return CurrentUser.Deny(this, CurrentUser.Admin);

        string? error = null;
        if (recipientId == null || !_db.People.Any(p => p.PersonId == recipientId))
            error = "Choose the person who should receive the notification.";
        else if (string.IsNullOrWhiteSpace(message))
            error = "The message is required. Type the text of the notification.";
        else if (message.Length > 500)
            error = "The message is too long. Use at most 500 characters.";
        else if (!Categories.Contains(category))
            error = "Choose a category from the list.";
        else if (!Urgencies.Contains(urgency))
            error = "Choose an urgency: Low, Medium or High.";

        if (error != null)
        {
            ViewBag.Error = error;
            ViewBag.Message = message;
            LoadSendLists(recipientId, category, urgency);
            return View();
        }

        string result = ProcRunner.Run(_db, "SendNotification",
            ProcRunner.P("@recipient_id", recipientId),
            ProcRunner.P("@message", message!.Trim()),
            ProcRunner.P("@category", category),
            ProcRunner.P("@urgency", urgency));

        bool ok = ProcRunner.Succeeded(result);
        if (ok)
        {
            string who = _db.People.Where(p => p.PersonId == recipientId).Select(p => p.FullName).First();
            ViewBag.Success = result + " (to " + who + ").";
        }
        else
        {
            ViewBag.Error = result + ". Check the values below and send again.";
            ViewBag.Message = message;
        }
        LoadSendLists(ok ? null : recipientId, ok ? null : category, ok ? null : urgency);
        return View();
    }

    // ---------- Every user: my notifications ----------

    // GET /Notifications?unreadOnly=true
    [HttpGet]
    public IActionResult Index(bool unreadOnly = false)
    {
        if (CurrentUser.Role(HttpContext) == null) return RedirectToAction("Index", "ActAs");
        int? personId = CurrentUser.PersonId(HttpContext);

        ViewBag.UnreadOnly = unreadOnly;
        if (personId == null)
        {
            // The admin account of the temporary "Act as" page is not linked to a person row
            ViewBag.Info = "This account is not linked to a person record, so it has no notification inbox. " +
                           "Sign in as a person (student, academic, professor...) to read notifications.";
            return View(new List<NotificationResult>());
        }

        List<NotificationResult> rows = _db.Database
            .SqlQuery<NotificationResult>($"SELECT * FROM dbo.ViewMyNotifications({personId}, {unreadOnly})")
            .AsEnumerable().OrderByDescending(n => n.Timestamp).ThenByDescending(n => n.NotifId).ToList();

        ViewBag.UnreadCount = _db.Database
            .SqlQuery<int>($"SELECT dbo.GetUnreadCount({personId}) AS [Value]").AsEnumerable().First();

        if (rows.Count == 0)
            ViewBag.Info = unreadOnly ? "You have no unread notifications." : "You have no notifications yet.";
        return View(rows);
    }

    // POST /Notifications/MarkRead -> procedure MarkNotificationRead
    [HttpPost, ValidateAntiForgeryToken]
    public IActionResult MarkRead(int notifId, bool unreadOnly = false)
    {
        int? personId = CurrentUser.PersonId(HttpContext);
        if (personId == null) return RedirectToAction("Index", "ActAs");

        string result = ProcRunner.Run(_db, "MarkNotificationRead",
            ProcRunner.P("@notif_id", notifId),
            ProcRunner.P("@recipient_id", personId));

        // This procedure's success text is "NOTIFICATION MARKED AS READ" (no word "success")
        if (result.Contains("MARKED AS READ", StringComparison.OrdinalIgnoreCase))
            TempData["Success"] = result;
        else
            TempData["Error"] = result + ". Reload the page and try again.";
        return RedirectToAction("Index", new { unreadOnly });
    }

    // POST /Notifications/MarkAllRead -> procedure MarkAllNotificationsRead
    [HttpPost, ValidateAntiForgeryToken]
    public IActionResult MarkAllRead(bool unreadOnly = false)
    {
        int? personId = CurrentUser.PersonId(HttpContext);
        if (personId == null) return RedirectToAction("Index", "ActAs");

        string result = ProcRunner.Run(_db, "MarkAllNotificationsRead", ProcRunner.P("@recipient_id", personId));

        if (result.Contains("MARKED AS READ", StringComparison.OrdinalIgnoreCase))
            TempData["Success"] = result;
        else
            TempData["Error"] = result + ". Reload the page and try again.";
        return RedirectToAction("Index", new { unreadOnly });
    }

    // ---------- Helpers ----------

    private void LoadSendLists(int? recipient = null, string? category = null, string? urgency = null)
    {
        ViewBag.People = new SelectList(
            _db.People.OrderBy(p => p.FullName)
                      .Select(p => new { p.PersonId, Text = p.FullName + " (" + p.Email + ")" }).ToList(),
            "PersonId", "Text", recipient);
        ViewBag.Categories = new SelectList(Categories, category);
        ViewBag.Urgencies = new SelectList(Urgencies, urgency);
    }
}

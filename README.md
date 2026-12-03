# GIU Germany Connect — Milestone 3

ASP.NET Core MVC web app on top of our Milestone 2 database (INCS103 Databases).
**Deadline: 12 Dec 2026.**

The project lives in [`GermanyConnect/`](GermanyConnect). Our SQL scripts are in [`GermanyConnect/docs/`](GermanyConnect/docs).

---

## Quick GitHub tutorial (10 minutes)

### The idea in one minute

- **Repository (repo)**: this project's shared folder online. Everyone has a copy on their laptop.
- **Commit**: a saved snapshot of your changes, with a short message.
- **Push**: upload your commits to GitHub. **Pull**: download everyone else's.
- **Branch**: your own copy of the code to work on without breaking anyone else's. `main` is the version everyone agrees works.
- **Pull Request (PR)**: asking to merge your branch into `main`. Someone looks at it, then clicks **Merge**.

The workflow: **pull `main` → make your branch → code → commit → push → open PR → merge.**

### 1. Get access (once)

1. Make a GitHub account at github.com if you don't have one, and send your username to Ahmed.
2. Accept the invite. It comes by email, or you can find it at github.com/notifications.

### 2. Get the code on your laptop (once)

**Easiest: GitHub Desktop** (desktop.github.com, Windows and Mac)
1. Sign in with your GitHub account.
2. **File → Clone repository** → pick `germany-connect` → **Clone**.

**Or in the terminal:**
```
git clone https://github.com/sarhanpriv-coder/germany-connect.git
```

Then open `GermanyConnect/GermanyConnect.csproj` in Visual Studio, Rider or VS Code.

### 3. Every time you start working

**GitHub Desktop:**
1. Switch **Current branch** to `main` → click **Fetch origin** / **Pull origin**.
2. **Current branch → New branch**, name it after your part (e.g. `component-3`) → **Create**.
   (If your branch already exists, switch to it and choose **Branch → Update from main**.)

**Terminal:**
```
git checkout main
git pull
git checkout -b component-3        # first time
# or, if the branch exists:
git checkout component-3
git merge main
```

### 4. Save and upload your work

**GitHub Desktop:** tick the changed files → write a summary (e.g. "Add opportunities page") → **Commit to component-3** → **Push origin**.

**Terminal:**
```
git add .
git commit -m "Add opportunities page"
git push -u origin component-3
```

Commit small and often, at least once per working session.

### 5. Merge your part into `main`

1. On the repo page on GitHub, click **Compare & pull request** (or **Pull requests → New**).
2. Base: `main`, compare: your branch → **Create pull request**.
3. Someone else on the team opens **Files changed**, checks it, and clicks **Merge pull request**.
4. Everyone then pulls `main` again (step 3).

### If you get a merge conflict

Git shows the file with both versions:
```
<<<<<<< HEAD
their version
=======
your version
>>>>>>> component-3
```
Keep the right lines, delete the `<<<<<<<`, `=======`, `>>>>>>>` markers, then commit. If you're not sure, ask the person who wrote the other version before deleting their code.

---

## Team rules

1. **Never commit directly to `main`.** Always use a branch + PR.
2. **Stay in your own files.** Put your controllers in `Controllers/<YourArea>Controller.cs` and your views in `Views/<YourArea>/`.
3. **Shared files are small edits only, and you tell the group first:** `Views/Shared/_Layout.cshtml`, `_RoleMenu.cshtml`, `Program.cs`, `GermanyConnect.csproj`, `Models/AppDbContext.cs`.
4. **Pull `main` every day.** Small merges are easy. One giant merge on 11 Dec is not.
5. **Never commit `bin/`, `obj/`, `.vs/`.** The `.gitignore` already handles this, so don't force-add them.
6. **Changing the database?** Update the script in `docs/` (`Tables.sql` / `Procedures.sql`) in the same PR and tell everyone to re-run it.

---

## Running the project

1. Install the **.NET 11 SDK** (the project targets `net11.0`).
2. Create the database on your own SQL Server by running, in order:
   `docs/Tables.sql` → `docs/Procedures.sql` → `docs/Insertions.sql`
3. Set **your own** connection string, without editing `appsettings.json`, so it doesn't conflict with everyone else's. In the `GermanyConnect/` folder, run:
   ```
   dotnet user-secrets set "ConnectionStrings:DefaultConnection" "Server=YOUR_SERVER;Database=GIUConnect;Trusted_Connection=True;TrustServerCertificate=True"
   ```
   (Windows with SQL Server Express usually uses `Server=localhost\SQLEXPRESS` and `Trusted_Connection=True`.)
4. Run it: `dotnet run`, or press ▶ in your IDE.

## Who does what

| Component | Owner | Branch |
|---|---|---|
| 1. Academic Catalogue & Student Profiles | Ahmed | `component-1-2` |
| 2. Cooperation Agreements & Professor Visits | Ahmed | `component-1-2` |
| 3. | | |
| 4. | | |
| 5. | | |

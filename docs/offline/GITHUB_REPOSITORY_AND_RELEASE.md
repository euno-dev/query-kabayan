# Upload Query, Kabayan! to your own GitHub repository

## GitHub account and permissions

A GitHub account was confirmed connected as **`euno-dev`**. The connector offers file/commit operations on repositories but **does not expose a create-repository action**. The two existing repositories belong to unrelated projects and were not modified. The following steps will create a **new repository belonging to your account** on your Windows computer. A private repository is safer initially because the ZIP includes original artwork and user-supplied sound files; check licenses before making a source repo public.

## Option A — One script from PowerShell (quickest)

After installing Git for Windows and GitHub CLI, run `gh auth login` as **euno-dev** and then run the bundled script from the extracted project root:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\create_private_github_repo.ps1
```

The script checks the signed-in account, requires that `euno-dev/query-kabayan` does not already exist, creates a private repository, and pushes the complete sanitized source. It has not been executed here.

## Option B — Manual GitHub CLI commands

1. Install Git for Windows and GitHub CLI (`gh`), then run `gh auth login` and sign in to your own GitHub account.
2. Extract the offline project ZIP. Open PowerShell **inside the `filipino_sql_game` project root**.
3. Run:

```powershell
git init
git add .
git commit -m "Standalone offline Query Kabayan Flutter SQLite edition"
git branch -M main
gh repo create query-kabayan --private --source=. --remote=origin --push
```

The target should be `https://github.com/euno-dev/query-kabayan`. Verify that the account/repository URL is correct in the command output; it does not exist yet merely because it is printed here.

If your Git identity is not configured, Git may first request `git config user.name` and `git config user.email`. Use your own preferred Git identity.

## Option C — GitHub website

1. Visit <https://github.com/new> while signed in as `euno-dev`.
2. Set repository name to `query-kabayan`; choose **Private** initially; do not initialize with a README (the project already contains one).
3. From the project root:

```powershell
git init
git add .
git commit -m "Standalone offline Query Kabayan Flutter SQLite edition"
git branch -M main
git remote add origin https://github.com/euno-dev/query-kabayan.git
git push -u origin main
```

## GitHub Actions: automated offline releases

Once source is pushed, go to **Actions → Offline Android and Windows builds → Run workflow**. On a successful run, download:

- `Query_Kabayan_Android_APK` — an Android APK build artifact.
- `Query_Kabayan_Windows_App` — the complete Windows Flutter Release application directory, including runtime files.

Do not treat the workflow as successful until the checks turn green and both artifacts exist. This workflow has **not been run** here. Flutter's first-time platform scaffolding is generated during CI because the historical ZIP contains no `android/` or `windows/` directories.

## Repository hygiene

- `.gitignore` excludes `.env`, local saves, signing keys, build outputs and `dist/`.
- Generated `practice.sqlite` and `content.sqlite` are **intentional public-ish course assets** and may be committed as exercise data; no real student information is included.
- Do not push actual SQL credentials, API keys, signing keys, private photos or music without publication permission.
- `backend/` and original MySQL scripts are historical references. Running them is **not required** by standalone players.
- For updates, use `git add .`, `git commit -m "Describe change"`, and `git push`.

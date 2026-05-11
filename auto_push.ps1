$baseDir = "D:\" 
$githubUser = "PatelPrinci"
$createdRepos = @()

Get-ChildItem $baseDir -Directory | ForEach-Object {

    $folder = $_.FullName
    $repoName = $_.Name

    Write-Host "Checking project: $repoName"

    # Skip empty folders
    if ((Get-ChildItem $folder -Recurse -File | Measure-Object).Count -eq 0) {
        Write-Host "Empty folder, skipping..."
        return
    }

    cd $folder

    # Init git if not present
    if (!(Test-Path "$folder\.git")) {
        git init
        git add .
        git commit -m "Initial commit"
    }

    # Check repo existence
    $repoExists = gh repo view "$githubUser/$repoName" 2>$null

    if (!$repoExists) {
        Write-Host "Creating repo and pushing: $repoName"
        gh repo create "$repoName" --public --source="$folder" --remote=origin --push
        
        $repoLink = "https://github.com/$githubUser/$repoName"
        $createdRepos += "$repoName  →  $repoLink"
    }
    else {
        Write-Host "Repo already exists, skipping..."
    }

    cd $baseDir
}

# FINAL REPORT
Write-Host ""
Write-Host "=============================="
Write-Host "🎉 CREATED REPOSITORIES"
Write-Host "=============================="

$createdRepos | ForEach-Object { Write-Host $_ }
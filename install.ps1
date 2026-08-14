# =============================================================================
# Comet Flash Installer
# =============================================================================
# Installs: 9 comet-flash skills + 20 Superpowers/OpenSpec skills +
#           4 rules + 2 checker scripts
# Auto-installs missing dependencies: OpenSpec CLI, PyYAML (mirror sources)
# =============================================================================

param(
    [string]$ApiKey = "",
    [switch]$SkipDeps = $false
)

$ErrorActionPreference = "Continue"

# ---- Mirror configuration (corporate environment) ----
$NPM_MIRROR = "https://registry.npmmirror.com"
$PIP_MIRROR = "https://pypi.tuna.tsinghua.edu.cn/simple"

# ---- Target directories ----
$targetClaude = Join-Path $env:USERPROFILE ".claude"
$targetSkills = Join-Path $targetClaude "skills"
$targetRules  = Join-Path $targetClaude "rules"
$sourceRoot   = Split-Path -Parent $MyInvocation.MyCommand.Path

Write-Host "=== Comet Flash Installer ===" -ForegroundColor Cyan
Write-Host "Source: $sourceRoot"
Write-Host "Target: $targetClaude"
Write-Host ""

# =============================================================================
# Step 0: Environment check & auto-install dependencies
# =============================================================================
if (-not $SkipDeps) {
    Write-Host "--- Step 0/6: Environment Check & Dependencies ---" -ForegroundColor Cyan

    $nodeOk = $false
    $pythonOk = $false
    $pythonCmd = $null

    # ---- Git ----
    try {
        $gitVer = (git --version 2>$null)
        if ($gitVer) { Write-Host "  [OK] Git: $gitVer" -ForegroundColor Green }
        else { throw "not found" }
    } catch {
        Write-Host "  [WARN] Git not found (needed for commits/hooks)" -ForegroundColor Yellow
    }

    # ---- Bash ----
    try {
        $bashVer = (bash --version 2>$null | Select-Object -First 1)
        if ($bashVer) { Write-Host "  [OK] Bash: $bashVer" -ForegroundColor Green }
        else { throw "not found" }
    } catch {
        Write-Host "  [WARN] Bash not found (needed for comet-flash-check.sh)" -ForegroundColor Yellow
    }

    # ---- Node.js ----
    try {
        $nodeVer = (node --version 2>$null)
        if ($nodeVer) { Write-Host "  [OK] Node.js: $nodeVer" -ForegroundColor Green; $nodeOk = $true }
        else { throw "not found" }
    } catch {
        Write-Host "  [WARN] Node.js not found (OpenSpec CLI needs Node.js)" -ForegroundColor Yellow
    }

    # ---- Python 3 ----
    try {
        $pyVer = (python --version 2>$null)
        if ($pyVer) { Write-Host "  [OK] Python: $pyVer" -ForegroundColor Green; $pythonOk = $true; $pythonCmd = "python" }
        else { throw "not found" }
    } catch {
        try {
            $pyVer = (python3 --version 2>$null)
            if ($pyVer) { Write-Host "  [OK] Python: $pyVer" -ForegroundColor Green; $pythonOk = $true; $pythonCmd = "python3" }
            else { throw "not found" }
        } catch {
            Write-Host "  [WARN] Python 3 not found (needed by company-rules-check.py)" -ForegroundColor Yellow
        }
    }

    # ---- OpenSpec CLI (auto-install) ----
    if ($nodeOk) {
        try {
            $osVer = (openspec --version 2>$null)
            if ($osVer) { Write-Host "  [OK] OpenSpec CLI: v$osVer" -ForegroundColor Green }
            else { throw "not found" }
        } catch {
            Write-Host "  [...] Installing OpenSpec CLI (mirror: $NPM_MIRROR)..." -ForegroundColor Magenta
            npm install -g @fission-ai/openspec --registry=$NPM_MIRROR 2>&1 | Out-Null
            if ($LASTEXITCODE -eq 0) {
                try {
                    $osVer = (openspec --version 2>$null)
                    Write-Host "  [OK] OpenSpec CLI installed: v$osVer" -ForegroundColor Green
                } catch {
                    Write-Host "  [FAIL] OpenSpec CLI installed but not callable; check PATH" -ForegroundColor Red
                }
            } else {
                Write-Host "  [FAIL] OpenSpec CLI install failed" -ForegroundColor Red
                Write-Host "         Manual: npm install -g @fission-ai/openspec --registry=$NPM_MIRROR" -ForegroundColor Gray
            }
        }
    }

    # ---- PyYAML (auto-install) ----
    if ($pythonOk) {
        try {
            & $pythonCmd -c "import yaml" 2>$null
            Write-Host "  [OK] PyYAML: installed" -ForegroundColor Green
        } catch {
            Write-Host "  [...] Installing PyYAML (mirror: $PIP_MIRROR)..." -ForegroundColor Magenta
            & $pythonCmd -m pip install pyyaml -i $PIP_MIRROR --quiet 2>&1 | Out-Null
            if ($LASTEXITCODE -eq 0) { Write-Host "  [OK] PyYAML installed" -ForegroundColor Green }
            else {
                Write-Host "  [FAIL] PyYAML install failed" -ForegroundColor Red
                Write-Host "         Manual: pip install pyyaml -i $PIP_MIRROR" -ForegroundColor Gray
            }
        }
    }

    Write-Host ""
} else {
    Write-Host "--- Step 0/6: Dependencies skipped (-SkipDeps) ---" -ForegroundColor Cyan
    Write-Host ""
}

# =============================================================================
# Step 1: Create directories
# =============================================================================
Write-Host "--- Step 1/6: Create Directories ---" -ForegroundColor Cyan
$dirs = @($targetClaude, $targetSkills, $targetRules)
foreach ($d in $dirs) {
    if (-not (Test-Path $d)) {
        New-Item -ItemType Directory -Path $d -Force | Out-Null
        Write-Host "  [NEW] $d" -ForegroundColor Green
    } else {
        Write-Host "  [OK] $d" -ForegroundColor Green
    }
}
Write-Host ""

# =============================================================================
# Step 2: Install Comet Flash skills (9 skills)
# =============================================================================
Write-Host "--- Step 2/6: Install Comet Flash Skills ---" -ForegroundColor Cyan
$sourceSkills = Join-Path $sourceRoot "skills"
$flashCount = 0
$flashUpdated = 0
if (Test-Path $sourceSkills) {
    foreach ($srcDir in (Get-ChildItem $sourceSkills -Directory)) {
        $dstPath = Join-Path $targetSkills $srcDir.Name
        $wasExisting = Test-Path $dstPath
        if ($wasExisting) { Remove-Item $dstPath -Recurse -Force; $flashUpdated++ }
        Copy-Item $srcDir.FullName $dstPath -Recurse -Force
        if (Test-Path $dstPath) {
            $tag = if ($wasExisting) { "UPDATE" } else { "NEW" }
            $color = if ($wasExisting) { "Yellow" } else { "Green" }
            Write-Host "  [$tag] $($srcDir.Name)" -ForegroundColor $color
        } else {
            Write-Host "  [FAIL] $($srcDir.Name)" -ForegroundColor Red
        }
        $flashCount++
    }
}
Write-Host "  Flash skills: $flashCount ($flashUpdated updated, $($flashCount - $flashUpdated) new)" -ForegroundColor Cyan
Write-Host ""

# =============================================================================
# Step 3: Install Superpowers + OpenSpec skills (20 skills)
# =============================================================================
Write-Host "--- Step 3/6: Install Superpowers + OpenSpec Skills ---" -ForegroundColor Cyan
$sourceSp = Join-Path $sourceRoot "superpowers"
$spCount = 0
$spUpdated = 0
if (Test-Path $sourceSp) {
    foreach ($srcDir in (Get-ChildItem $sourceSp -Directory)) {
        # Skip if a comet-flash skill with the same name already exists (shouldn't happen)
        $dstPath = Join-Path $targetSkills $srcDir.Name
        $wasExisting = Test-Path $dstPath
        if ($wasExisting) { Remove-Item $dstPath -Recurse -Force; $spUpdated++ }
        Copy-Item $srcDir.FullName $dstPath -Recurse -Force
        if (Test-Path $dstPath) {
            $tag = if ($wasExisting) { "UPDATE" } else { "NEW" }
            $color = if ($wasExisting) { "Yellow" } else { "Green" }
            Write-Host "  [$tag] $($srcDir.Name)" -ForegroundColor $color
        } else {
            Write-Host "  [FAIL] $($srcDir.Name)" -ForegroundColor Red
        }
        $spCount++
    }
}
Write-Host "  Superpowers+OpenSpec skills: $spCount ($spUpdated updated, $($spCount - $spUpdated) new)" -ForegroundColor Cyan
Write-Host ""

# =============================================================================
# Step 4: Install rules (4 rules)
# =============================================================================
Write-Host "--- Step 4/6: Install Rules ---" -ForegroundColor Cyan
$sourceRules = Join-Path $sourceRoot "rules"
$ruleCount = 0
if (Test-Path $sourceRules) {
    foreach ($ruleFile in (Get-ChildItem $sourceRules -Filter "*.md")) {
        $dstFile = Join-Path $targetRules $ruleFile.Name
        Copy-Item $ruleFile.FullName $dstFile -Force
        Write-Host "  [OK] $($ruleFile.Name)" -ForegroundColor Green
        $ruleCount++
    }
}
Write-Host "  Rules: $ruleCount" -ForegroundColor Cyan
Write-Host ""

# =============================================================================
# Step 5: Install checker scripts (2 scripts)
# =============================================================================
Write-Host "--- Step 5/6: Install Checker Scripts ---" -ForegroundColor Cyan

$checkSrc = Join-Path $sourceRoot "comet-flash-check.sh"
$checkDst = Join-Path $targetSkills "comet-flash\comet-flash-check.sh"
if (Test-Path $checkSrc) {
    Copy-Item $checkSrc $checkDst -Force
    Write-Host "  [OK] comet-flash-check.sh (traceability verifier)" -ForegroundColor Green
}

$pyCheckSrc = Join-Path $sourceRoot "company-rules-check.py"
$pyCheckDst = Join-Path $targetSkills "comet-flash\company-rules-check.py"
if (Test-Path $pyCheckSrc) {
    Copy-Item $pyCheckSrc $pyCheckDst -Force
    Write-Host "  [OK] company-rules-check.py (C++/Qt standards checker)" -ForegroundColor Green
}
Write-Host ""

# =============================================================================
# Step 6: Self-check
# =============================================================================
Write-Host "--- Step 6/6: Self-Check ---" -ForegroundColor Cyan
$allOk = $true

# ---- Flash skills ----
Write-Host "  [Comet Flash]" -ForegroundColor Gray
$flashSkills = @("comet-flash", "comet-flash-open", "comet-flash-design",
    "comet-flash-spec-pack", "comet-flash-build", "comet-flash-verify",
    "comet-flash-archive", "comet-flash-hotfix", "comet-flash-tweak")
foreach ($s in $flashSkills) {
    $f = Join-Path $targetSkills "$s\SKILL.md"
    if (Test-Path $f) { Write-Host "    [OK] $s" -ForegroundColor Green }
    else { Write-Host "    [MISS] $s" -ForegroundColor Red; $allOk = $false }
}

# ---- Superpowers + OpenSpec skills ----
Write-Host "  [Superpowers + OpenSpec]" -ForegroundColor Gray
# These are the skills that comet-flash references via Skill tool loading
$requiredSp = @("brainstorming", "executing-plans", "subagent-driven-development",
    "test-driven-development", "systematic-debugging", "requesting-code-review",
    "verification-before-completion", "finishing-a-development-branch",
    "using-git-worktrees", "writing-plans", "openspec-explore",
    "openspec-new-change", "openspec-verify-change")
foreach ($s in $requiredSp) {
    $f = Join-Path $targetSkills "$s\SKILL.md"
    if (Test-Path $f) { Write-Host "    [OK] $s" -ForegroundColor Green }
    else { Write-Host "    [MISS] $s" -ForegroundColor Red; $allOk = $false }
}

# ---- Scripts ----
Write-Host "  [Scripts]" -ForegroundColor Gray
$scripts = @("comet-flash\comet-flash-check.sh", "comet-flash\company-rules-check.py")
foreach ($s in $scripts) {
    $f = Join-Path $targetSkills $s
    if (Test-Path $f) { Write-Host "    [OK] $s" -ForegroundColor Green }
    else { Write-Host "    [MISS] $s" -ForegroundColor Red; $allOk = $false }
}

# ---- Rules ----
Write-Host "  [Rules]" -ForegroundColor Gray
$rules = @("company-rules.md", "comet-phase-guard.md", "local-first.md", "cpp-qt-check-hard-gate.md")
foreach ($r in $rules) {
    $f = Join-Path $targetRules $r
    if (Test-Path $f) { Write-Host "    [OK] $r" -ForegroundColor Green }
    else { Write-Host "    [MISS] $r" -ForegroundColor Red; $allOk = $false }
}

# ---- Dependencies ----
Write-Host "  [Dependencies]" -ForegroundColor Gray
try {
    $osVer = (openspec --version 2>$null)
    if ($osVer) { Write-Host "    [OK] OpenSpec CLI: v$osVer" -ForegroundColor Green }
    else { Write-Host "    [WARN] OpenSpec CLI unavailable" -ForegroundColor Yellow }
} catch { Write-Host "    [WARN] OpenSpec CLI unavailable" -ForegroundColor Yellow }

try {
    $pyCmd = $null
    try { python --version 2>$null | Out-Null; $pyCmd = "python" }
    catch { try { python3 --version 2>$null | Out-Null; $pyCmd = "python3" } catch {} }
    if ($pyCmd) {
        try {
            & $pyCmd -c "import yaml" 2>$null
            Write-Host "    [OK] Python + PyYAML" -ForegroundColor Green
        } catch {
            Write-Host "    [WARN] PyYAML missing. Run: pip install pyyaml -i $PIP_MIRROR" -ForegroundColor Yellow
        }
        # Verify checker runs
        $checkerPath = Join-Path $targetSkills "comet-flash\company-rules-check.py"
        if (Test-Path $checkerPath) {
            & $pyCmd $checkerPath --format text 2>&1 | Out-Null
            if ($LASTEXITCODE -eq 0 -or $LASTEXITCODE -eq 1) {
                Write-Host "    [OK] company-rules-check.py functional" -ForegroundColor Green
            } else {
                Write-Host "    [WARN] company-rules-check.py may have issues (exit: $LASTEXITCODE)" -ForegroundColor Yellow
            }
        }
    }
} catch { Write-Host "    [SKIP] Python check skipped" -ForegroundColor DarkGray }

Write-Host ""
if ($allOk) {
    Write-Host "============================================" -ForegroundColor Green
    Write-Host "  Comet Flash ready." -ForegroundColor Green
    Write-Host "============================================" -ForegroundColor Green
    Write-Host ""
    Write-Host "  Router:  /comet-flash" -ForegroundColor Yellow
    Write-Host "  Start:   /comet-flash-open <your idea>" -ForegroundColor Yellow
    Write-Host ""
} else {
    Write-Host "============================================" -ForegroundColor Red
    Write-Host "  Some items missing. Check above." -ForegroundColor Red
    Write-Host "============================================" -ForegroundColor Red
}

Write-Host ""
Read-Host "Press Enter to exit"

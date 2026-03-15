# ================================================================
# AUTO INSTALL TOOL - GitHub Edition
# Chay: irm https://raw.githubusercontent.com/USER/REPO/main/install.ps1 | iex
# ================================================================
$ErrorActionPreference = "SilentlyContinue"
[System.Windows.Forms.Application]::EnableVisualStyles()
[System.Windows.Forms.Application]::SetCompatibleTextRenderingDefault($false)
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# ================================================================
# APP LIST: Group | Name | WinGetID | ChocoID
# ================================================================
$APPS = @(
    "TRINH DUYET WEB|Google Chrome|Google.Chrome|googlechrome"
    "TRINH DUYET WEB|Mozilla Firefox|Mozilla.Firefox|firefox"
    "VAN PHONG|Microsoft Teams|Microsoft.Teams|microsoft-teams"
    "VAN PHONG|WPS Office CN|Kingsoft.WPSOffice.CN|wps-office-cn"
    "VAN PHONG|Sogou Input|Sogou.SogouInput|"
    "VAN PHONG|UniKey|Unikey.Unikey|"
    "LIEN LAC|Telegram|Telegram.TelegramDesktop|telegram"
    "LIEN LAC|WhatsApp|WhatsApp.WhatsApp|whatsapp"
    "LIEN LAC|Skype|Microsoft.Skype|skype"
    "LIEN LAC|Zalo|VNG.Zalo|"
    "TRUY CAP XA|UltraViewer|UltraViewer.UltraViewer|ultraviewer"
    "TRUY CAP XA|TeamViewer|TeamViewer.TeamViewer|teamviewer"
    "TRUY CAP XA|AnyDesk|AnyDesk.AnyDesk|anydesk"
    "TIEN ICH|7-Zip|7zip.7zip|7zip"
    "TIEN ICH|WinRAR|RARLab.WinRAR|winrar"
    "TIEN ICH|Notepad++|Notepad++.Notepad++|notepadplusplus"
    "TIEN ICH|VLC Player|VideoLAN.VLC|vlc"
    "TIEN ICH|Adobe Reader|Adobe.Acrobat.Reader.64-bit|adobereader"
)

$GRP_COLORS = @{
    "TRINH DUYET WEB" = [System.Drawing.Color]::FromArgb(79,195,247)
    "VAN PHONG"       = [System.Drawing.Color]::FromArgb(129,199,132)
    "LIEN LAC"        = [System.Drawing.Color]::FromArgb(206,147,216)
    "TRUY CAP XA"     = [System.Drawing.Color]::FromArgb(255,171,64)
    "TIEN ICH"        = [System.Drawing.Color]::FromArgb(244,143,177)
}

# ================================================================
# CHECK WINGET + CHOCOLATEY
# ================================================================
$script:hasWinget = $false
$script:hasChoco  = $false

try { $null = winget --version 2>$null; if ($LASTEXITCODE -eq 0) { $script:hasWinget = $true } } catch {}
try { $null = choco --version 2>$null; if ($LASTEXITCODE -eq 0) { $script:hasChoco  = $true } } catch {}

# ================================================================
# INSTALL WINGET
# ================================================================
function Install-WinGet {
    try {
        $url = "https://aka.ms/getwinget"
        $out = "$env:TEMP\winget.msixbundle"
        (New-Object System.Net.WebClient).DownloadFile($url, $out)
        Add-AppxPackage $out -ErrorAction Stop
        $null = winget --version 2>$null
        if ($LASTEXITCODE -eq 0) { $script:hasWinget = $true; return $true }
    } catch {}
    return $false
}

# ================================================================
# INSTALL CHOCOLATEY
# ================================================================
function Install-Choco {
    try {
        Set-ExecutionPolicy Bypass -Scope Process -Force
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
        Invoke-Expression ((New-Object Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))
        $env:Path += ";$env:ProgramData\chocolatey\bin"
        $null = choco --version 2>$null
        if ($LASTEXITCODE -eq 0) { $script:hasChoco = $true; return $true }
    } catch {}
    return $false
}

# ================================================================
# CHECK APP INSTALLED VIA REGISTRY
# ================================================================
function IsInstalled($name) {
    $regs = @(
        "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*",
        "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*",
        "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*"
    )
    $shortName = $name
    if ($shortName.Contains(" CN")) { $shortName = $shortName.Replace(" CN","") }
    foreach ($r in $regs) {
        if (Get-ItemProperty $r -ErrorAction SilentlyContinue |
            Where-Object { $_.DisplayName -like "*$shortName*" }) {
            return $true
        }
    }
    return $false
}

# ================================================================
# FORM
# ================================================================
$form = New-Object System.Windows.Forms.Form
$form.Text = "Auto Install Tool - GitHub Edition"
$form.Size = New-Object System.Drawing.Size(700,740)
$form.StartPosition = "CenterScreen"
$form.BackColor = [System.Drawing.Color]::FromArgb(13,17,23)
$form.ForeColor = [System.Drawing.Color]::White
$form.FormBorderStyle = "FixedSingle"
$form.MaximizeBox = $false
$form.Font = New-Object System.Drawing.Font("Segoe UI",9)

# HEADER
$hdr = New-Object System.Windows.Forms.Panel
$hdr.Dock = "Top"
$hdr.Height = 70
$hdr.BackColor = [System.Drawing.Color]::FromArgb(22,30,42)
$form.Controls.Add($hdr)

$lbTitle = New-Object System.Windows.Forms.Label
$lbTitle.Text = "AUTO INSTALL TOOL"
$lbTitle.Font = New-Object System.Drawing.Font("Segoe UI",18,[System.Drawing.FontStyle]::Bold)
$lbTitle.ForeColor = [System.Drawing.Color]::FromArgb(88,166,255)
$lbTitle.Location = New-Object System.Drawing.Point(16,8)
$lbTitle.Size = New-Object System.Drawing.Size(420,32)
$hdr.Controls.Add($lbTitle)

$lbSub = New-Object System.Windows.Forms.Label
$lbSub.Text = "GitHub Edition  |  WinGet + Chocolatey  |  18 apps"
$lbSub.Font = New-Object System.Drawing.Font("Segoe UI",8)
$lbSub.ForeColor = [System.Drawing.Color]::FromArgb(100,110,130)
$lbSub.Location = New-Object System.Drawing.Point(18,44)
$lbSub.Size = New-Object System.Drawing.Size(400,16)
$hdr.Controls.Add($lbSub)

# Package manager status badges
function MakeStatusBadge($txt,$x,$ok) {
    $l = New-Object System.Windows.Forms.Label
    $l.Text = $txt
    $l.Font = New-Object System.Drawing.Font("Segoe UI",7,[System.Drawing.FontStyle]::Bold)
    $l.Location = New-Object System.Drawing.Point($x,25)
    $l.Size = New-Object System.Drawing.Size(110,18)
    if ($ok) { $l.ForeColor = [System.Drawing.Color]::FromArgb(63,185,80) }
    else      { $l.ForeColor = [System.Drawing.Color]::FromArgb(255,100,80) }
    return $l
}

$lbWG = MakeStatusBadge "[WinGet: $(if($script:hasWinget){'OK'}else{'Missing'})]" 490 $script:hasWinget
$lbCH = MakeStatusBadge "[Choco:  $(if($script:hasChoco) {'OK'}else{'Missing'})]" 490 $script:hasChoco
$lbWG.Location = New-Object System.Drawing.Point(490,12)
$lbCH.Location = New-Object System.Drawing.Point(490,32)
$hdr.Controls.Add($lbWG)
$hdr.Controls.Add($lbCH)

# TOOLBAR
$tb = New-Object System.Windows.Forms.Panel
$tb.Location = New-Object System.Drawing.Point(15,77)
$tb.Size = New-Object System.Drawing.Size(660,30)
$form.Controls.Add($tb)

function MkBtn($t,$x,$w,$r,$g,$b) {
    $btn = New-Object System.Windows.Forms.Button
    $btn.Text = $t; $btn.Location = New-Object System.Drawing.Point($x,0)
    $btn.Size = New-Object System.Drawing.Size($w,28); $btn.FlatStyle = "Flat"
    $btn.BackColor = [System.Drawing.Color]::FromArgb(28,36,50)
    $btn.ForeColor = [System.Drawing.Color]::FromArgb($r,$g,$b)
    $btn.FlatAppearance.BorderColor = [System.Drawing.Color]::FromArgb(40,52,70)
    $btn.FlatAppearance.BorderSize = 1
    $btn.Cursor = [System.Windows.Forms.Cursors]::Hand
    $btn.Font = New-Object System.Drawing.Font("Segoe UI",8,[System.Drawing.FontStyle]::Bold)
    return $btn
}
$btnAll  = MkBtn "Chon Tat Ca"   0   130 88 166 255
$btnNone = MkBtn "Bo Chon Het"   138 130 255 100 80
$btnChk  = MkBtn "Kiem Tra"      276 100 255 166 0
$btnPkg  = MkBtn "Cai PKG Tools" 384 150 150 230 150
$tb.Controls.Add($btnAll); $tb.Controls.Add($btnNone)
$tb.Controls.Add($btnChk); $tb.Controls.Add($btnPkg)

# SEARCH
$pS = New-Object System.Windows.Forms.Panel
$pS.Location = New-Object System.Drawing.Point(15,114)
$pS.Size = New-Object System.Drawing.Size(660,30)
$pS.BackColor = [System.Drawing.Color]::FromArgb(22,30,42)
$form.Controls.Add($pS)
$lbSI = New-Object System.Windows.Forms.Label
$lbSI.Text = "[S]"; $lbSI.Location = New-Object System.Drawing.Point(8,7)
$lbSI.Size = New-Object System.Drawing.Size(26,18)
$lbSI.ForeColor = [System.Drawing.Color]::FromArgb(88,166,255)
$pS.Controls.Add($lbSI)
$txS = New-Object System.Windows.Forms.TextBox
$txS.Location = New-Object System.Drawing.Point(36,5); $txS.Size = New-Object System.Drawing.Size(610,22)
$txS.BackColor = [System.Drawing.Color]::FromArgb(22,30,42)
$txS.ForeColor = [System.Drawing.Color]::FromArgb(100,110,130)
$txS.BorderStyle = "None"; $txS.Font = New-Object System.Drawing.Font("Segoe UI",10)
$txS.Text = "Tim kiem ung dung..."
$pS.Controls.Add($txS)

# APP LIST
$pList = New-Object System.Windows.Forms.Panel
$pList.Location = New-Object System.Drawing.Point(15,152)
$pList.Size = New-Object System.Drawing.Size(660,430)
$pList.AutoScroll = $true
$pList.BackColor = [System.Drawing.Color]::FromArgb(13,17,23)
$form.Controls.Add($pList)

$script:cbList = [System.Collections.Generic.List[System.Windows.Forms.CheckBox]]::new()

function BuildList($filter="") {
    $pList.Controls.Clear()
    $script:cbList.Clear()
    $y = 5; $lastG = ""
    foreach ($line in $APPS) {
        $p = $line.Split("|")
        $grp=$p[0]; $name=$p[1]; $wgId=$p[2]; $chId=$p[3]
        if ($filter -ne "" -and $name -notlike "*$filter*") { continue }
        if ($grp -ne $lastG) {
            $pH = New-Object System.Windows.Forms.Panel
            $pH.Size = New-Object System.Drawing.Size(640,26)
            $pH.Location = New-Object System.Drawing.Point(5,$y)
            $pH.BackColor = [System.Drawing.Color]::FromArgb(22,30,42)
            $pList.Controls.Add($pH)
            $gc = $GRP_COLORS[$grp]
            if (-not $gc) { $gc = [System.Drawing.Color]::Gray }
            $bar = New-Object System.Windows.Forms.Label
            $bar.Size = New-Object System.Drawing.Size(4,26); $bar.Location = New-Object System.Drawing.Point(0,0)
            $bar.BackColor = $gc; $pH.Controls.Add($bar)
            $lGN = New-Object System.Windows.Forms.Label
            $lGN.Text = $grp
            $lGN.Font = New-Object System.Drawing.Font("Segoe UI",8,[System.Drawing.FontStyle]::Bold)
            $lGN.ForeColor = $gc; $lGN.Location = New-Object System.Drawing.Point(12,5)
            $lGN.Size = New-Object System.Drawing.Size(400,16); $pH.Controls.Add($lGN)
            $lastG = $grp; $y += 30
        }
        $inst = IsInstalled $name
        $pI = New-Object System.Windows.Forms.Panel
        $pI.Size = New-Object System.Drawing.Size(640,44)
        $pI.Location = New-Object System.Drawing.Point(5,$y)
        $pI.BackColor = [System.Drawing.Color]::FromArgb(20,27,38)
        $pList.Controls.Add($pI)
        $cb = New-Object System.Windows.Forms.CheckBox
        $cb.Checked = (-not $inst)
        $cb.Location = New-Object System.Drawing.Point(10,12)
        $cb.Size = New-Object System.Drawing.Size(20,20)
        $cb.BackColor = [System.Drawing.Color]::Transparent
        $cb.Tag = $line; $pI.Controls.Add($cb)
        $script:cbList.Add($cb)
        $lN = New-Object System.Windows.Forms.Label
        $lN.Text = $name
        $lN.Font = New-Object System.Drawing.Font("Segoe UI",10,[System.Drawing.FontStyle]::Bold)
        $lN.ForeColor = [System.Drawing.Color]::FromArgb(220,230,245)
        $lN.Location = New-Object System.Drawing.Point(38,5); $lN.Size = New-Object System.Drawing.Size(380,18)
        $pI.Controls.Add($lN)
        $lSt = New-Object System.Windows.Forms.Label
        $lSt.Location = New-Object System.Drawing.Point(38,23); $lSt.Size = New-Object System.Drawing.Size(300,13)
        $lSt.Font = New-Object System.Drawing.Font("Segoe UI",7)
        if ($inst) {
            $lSt.Text = "[OK] Da cai dat"; $lSt.ForeColor = [System.Drawing.Color]::FromArgb(63,185,80); $cb.Checked = $false
        } else {
            $lSt.Text = "[ ] Chua cai"; $lSt.ForeColor = [System.Drawing.Color]::FromArgb(100,110,130)
        }
        $pI.Controls.Add($lSt)
        # Method badge
        $method = if ($wgId -ne "" -and $script:hasWinget) { "WinGet" } elseif ($chId -ne "" -and $script:hasChoco) { "Choco" } else { "!" }
        $mColor = if ($method -eq "WinGet") { [System.Drawing.Color]::FromArgb(88,166,255) } elseif ($method -eq "Choco") { [System.Drawing.Color]::FromArgb(255,166,0) } else { [System.Drawing.Color]::FromArgb(255,80,80) }
        $lM = New-Object System.Windows.Forms.Label
        $lM.Text = $method; $lM.Font = New-Object System.Drawing.Font("Segoe UI",7,[System.Drawing.FontStyle]::Bold)
        $lM.ForeColor = $mColor; $lM.Location = New-Object System.Drawing.Point(590,13); $lM.Size = New-Object System.Drawing.Size(45,16)
        $pI.Controls.Add($lM)
        $y += 48
    }
}
BuildList

# PROGRESS
$pProg = New-Object System.Windows.Forms.Panel
$pProg.Location = New-Object System.Drawing.Point(15,590); $pProg.Size = New-Object System.Drawing.Size(660,6)
$pProg.BackColor = [System.Drawing.Color]::FromArgb(28,36,50); $form.Controls.Add($pProg)
$pFill = New-Object System.Windows.Forms.Panel
$pFill.Location = New-Object System.Drawing.Point(0,0); $pFill.Size = New-Object System.Drawing.Size(0,6)
$pFill.BackColor = [System.Drawing.Color]::FromArgb(88,166,255); $pProg.Controls.Add($pFill)

$lbStatus = New-Object System.Windows.Forms.Label
$lbStatus.Text = "San sang. Chon app va bam INSTALL NOW."
$lbStatus.Location = New-Object System.Drawing.Point(15,602); $lbStatus.Size = New-Object System.Drawing.Size(530,18)
$lbStatus.ForeColor = [System.Drawing.Color]::FromArgb(100,110,130)
$lbStatus.Font = New-Object System.Drawing.Font("Segoe UI",8); $form.Controls.Add($lbStatus)
$lbCnt = New-Object System.Windows.Forms.Label
$lbCnt.Location = New-Object System.Drawing.Point(570,602); $lbCnt.Size = New-Object System.Drawing.Size(100,18)
$lbCnt.ForeColor = [System.Drawing.Color]::FromArgb(100,110,130)
$lbCnt.Font = New-Object System.Drawing.Font("Segoe UI",8); $lbCnt.TextAlign = "MiddleRight"; $form.Controls.Add($lbCnt)

# LOG
$logBox = New-Object System.Windows.Forms.RichTextBox
$logBox.Location = New-Object System.Drawing.Point(15,624); $logBox.Size = New-Object System.Drawing.Size(660,0)
$logBox.BackColor = [System.Drawing.Color]::FromArgb(10,14,20)
$logBox.ForeColor = [System.Drawing.Color]::FromArgb(139,200,139)
$logBox.Font = New-Object System.Drawing.Font("Consolas",8)
$logBox.ReadOnly = $true; $logBox.BorderStyle = "None"; $form.Controls.Add($logBox)

function Log($msg,$col="DEF") {
    $mc = @{
        "OK"="63,185,80"; "ERR"="255,100,80"; "INF"="88,166,255"; "WRN"="255,166,0"; "DEF"="180,190,200"
    }
    $rgb = ($mc[$col] -split ",") | ForEach-Object { [int]$_ }
    $logBox.SelectionStart = $logBox.TextLength
    $logBox.SelectionColor = [System.Drawing.Color]::FromArgb($rgb[0],$rgb[1],$rgb[2])
    $logBox.AppendText("$msg`n"); $logBox.ScrollToCaret()
}

# INSTALL BUTTON
$btnInst = New-Object System.Windows.Forms.Button
$btnInst.Text = "INSTALL NOW"
$btnInst.Location = New-Object System.Drawing.Point(15,628); $btnInst.Size = New-Object System.Drawing.Size(660,46)
$btnInst.FlatStyle = "Flat"; $btnInst.FlatAppearance.BorderSize = 0
$btnInst.BackColor = [System.Drawing.Color]::FromArgb(35,134,54); $btnInst.ForeColor = [System.Drawing.Color]::White
$btnInst.Font = New-Object System.Drawing.Font("Segoe UI",13,[System.Drawing.FontStyle]::Bold)
$btnInst.Cursor = [System.Windows.Forms.Cursors]::Hand; $form.Controls.Add($btnInst)

# ================================================================
# EVENTS
# ================================================================
$txS.Add_GotFocus({ if ($txS.Text -eq "Tim kiem ung dung...") { $txS.Text=""; $txS.ForeColor=[System.Drawing.Color]::FromArgb(220,230,245) } })
$txS.Add_LostFocus({ if ($txS.Text -eq "") { $txS.Text="Tim kiem ung dung..."; $txS.ForeColor=[System.Drawing.Color]::FromArgb(100,110,130) } })
$txS.Add_TextChanged({ $f=$txS.Text; if ($f -eq "Tim kiem ung dung...") { $f="" }; BuildList $f })
$btnAll.Add_Click({ foreach ($cb in $script:cbList) { $cb.Checked = $true } })
$btnNone.Add_Click({ foreach ($cb in $script:cbList) { $cb.Checked = $false } })
$btnChk.Add_Click({ BuildList; [System.Windows.Forms.MessageBox]::Show("Da cap nhat!","OK","OK","Information") })

$btnPkg.Add_Click({
    $msg = "Se cai:`n"
    if (-not $script:hasWinget) { $msg += "- WinGet`n" }
    if (-not $script:hasChoco)  { $msg += "- Chocolatey`n" }
    if ($script:hasWinget -and $script:hasChoco) {
        [System.Windows.Forms.MessageBox]::Show("WinGet va Chocolatey da co san!","OK","OK","Information"); return
    }
    $r = [System.Windows.Forms.MessageBox]::Show($msg + "`nTiep tuc?","Cai Package Managers","YesNo","Question")
    if ($r -ne "Yes") { return }
    if (-not $script:hasWinget) {
        $lbStatus.Text = "Dang cai WinGet..."; $form.Refresh()
        if (Install-WinGet) { $lbWG.Text = "[WinGet: OK]"; $lbWG.ForeColor = [System.Drawing.Color]::FromArgb(63,185,80) }
    }
    if (-not $script:hasChoco) {
        $lbStatus.Text = "Dang cai Chocolatey..."; $form.Refresh()
        if (Install-Choco) { $lbCH.Text = "[Choco:  OK]"; $lbCH.ForeColor = [System.Drawing.Color]::FromArgb(63,185,80) }
    }
    BuildList
    $lbStatus.Text = "Xong! Package managers da san sang."
})

# ================================================================
# INSTALL LOGIC
# ================================================================
$btnInst.Add_Click({
    $sel = [System.Collections.Generic.List[object]]::new()
    foreach ($cb in $script:cbList) { if ($cb.Checked -and $cb.Tag) { $sel.Add($cb.Tag.ToString().Split("|")) } }
    if ($sel.Count -eq 0) {
        [System.Windows.Forms.MessageBox]::Show("Vui long chon it nhat 1 app!","Thong Bao","OK","Warning"); return
    }

    # Ensure at least one package manager
    if (-not $script:hasWinget -and -not $script:hasChoco) {
        $r = [System.Windows.Forms.MessageBox]::Show("Chua co WinGet hoac Chocolatey!`nBam 'Cai PKG Tools' truoc.","Thieu Package Manager","OK","Warning")
        return
    }

    # Expand form
    $form.Size = New-Object System.Drawing.Size(700,920)
    $logBox.Size = New-Object System.Drawing.Size(660,170)
    $btnInst.Location = New-Object System.Drawing.Point(15,802)
    $btnInst.Enabled = $false; $btnInst.Text = "Dang cai dat..."
    $btnInst.BackColor = [System.Drawing.Color]::FromArgb(30,40,55)

    $total=$sel.Count; $done=0; $okCnt=0; $skipCnt=0; $failCnt=0

    Log "=================================================" "INF"
    Log " CAI DAT $total APP  -  $(Get-Date -Format 'HH:mm:ss')" "INF"
    Log " WinGet: $(if($script:hasWinget){'OK'}else{'N/A'})  |  Choco: $(if($script:hasChoco){'OK'}else{'N/A'})" "INF"
    Log "=================================================" "INF"

    foreach ($p in $sel) {
        $done++
        $name=$p[1]; $wgId=$p[2]; $chId=$p[3]
        $pFill.Width = [int](($done/$total)*660)
        $lbCnt.Text = "$done / $total"
        $lbStatus.Text = "[$done/$total] Dang cai: $name..."
        $form.Refresh()

        Log "" "DEF"
        Log "[$done/$total] >>> $name" "WRN"

        if (IsInstalled $name) {
            Log "  --> Da cai san, bo qua!" "OK"; $skipCnt++; continue
        }

        $installed = $false

        # Thu WinGet truoc
        if ($wgId -ne "" -and $script:hasWinget) {
            Log "  --> [WinGet] $wgId" "INF"
            $proc = Start-Process "winget" -ArgumentList "install --id $wgId --silent --accept-package-agreements --accept-source-agreements" -Wait -PassThru -WindowStyle Hidden
            if ($proc.ExitCode -eq 0 -or $proc.ExitCode -eq -1978335189) {
                Log "  --> [OK] WinGet thanh cong!" "OK"; $okCnt++; $installed = $true
            } elseif ($proc.ExitCode -eq -1978335212) {
                Log "  --> [OK] Da co san (WinGet)!" "OK"; $skipCnt++; $installed = $true
            } else {
                Log "  --> [!] WinGet that bai (code: $($proc.ExitCode)), thu Chocolatey..." "WRN"
            }
        }

        # Fallback Chocolatey
        if (-not $installed -and $chId -ne "" -and $script:hasChoco) {
            Log "  --> [Choco] $chId" "INF"
            $proc2 = Start-Process "choco" -ArgumentList "install $chId -y --no-progress" -Wait -PassThru -WindowStyle Hidden
            if ($proc2.ExitCode -eq 0) {
                Log "  --> [OK] Chocolatey thanh cong!" "OK"; $okCnt++; $installed = $true
            } else {
                Log "  --> [X] Chocolatey that bai! Code: $($proc2.ExitCode)" "ERR"
            }
        }

        if (-not $installed) {
            Log "  --> [X] Khong the cai $name - Khong co package ID!" "ERR"; $failCnt++
        }
        $form.Refresh()
    }

    # Done
    $pFill.Width = 660
    $pFill.BackColor = [System.Drawing.Color]::FromArgb(63,185,80)
    Log "" "DEF"
    Log "=================================================" "INF"
    Log " HOAN TAT!  OK: $okCnt  |  Bo qua: $skipCnt  |  Loi: $failCnt" "OK"
    Log "=================================================" "INF"
    $lbStatus.Text = "Hoan tat!  OK: $okCnt  |  Bo qua: $skipCnt  |  Loi: $failCnt"
    $lbStatus.ForeColor = [System.Drawing.Color]::FromArgb(63,185,80)
    $btnInst.Enabled = $true; $btnInst.Text = "HOAN TAT - CHAY LAI?"
    $btnInst.BackColor = [System.Drawing.Color]::FromArgb(35,134,54)
    BuildList
    [System.Windows.Forms.MessageBox]::Show("CAI DAT HOAN TAT!`n`nThanh cong : $okCnt`nBo qua     : $skipCnt`nThat bai   : $failCnt","Hoan Thanh","OK","Information")
})

# ================================================================
$form.Add_Shown({ $form.Activate(); $form.Refresh(); $form.BringToFront(); $form.TopMost = $false })
$form.TopMost = $true
$form.Show()
[System.Windows.Forms.Application]::Run($form)

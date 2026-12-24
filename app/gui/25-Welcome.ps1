# John's Toolkit by nmx88 - Welcome guide on the first start, and the simple / full menu
# Part of the window code: app\Launcher.ps1 loads every file in app\gui in name order.

$SimpleHidden = @('NavDev', 'NavDiag')   # expert pages: hidden in the simple menu, still reachable with Search (Ctrl+K)
function Update-MenuMode {
    $simple = [bool]$App.Settings.simple
    foreach ($n in $SimpleHidden) { if ($UI[$n]) { if ($simple) { $UI[$n].Visibility = 'Collapsed' } else { $UI[$n].Visibility = 'Visible' } } }
}
function Show-Welcome {
    $App.WStep = 1
    if (-not $App.WGoals) { $App.WGoals = @{ clean = $true; speed = $true; gaming = $true; simple = $true } }
    $UI.Welcome.Visibility = 'Visible'
    Build-Welcome
}
function Hide-Welcome { $UI.Welcome.Visibility = 'Collapsed'; $App.Settings.welcomeDone = $true; Save-AppSettings $App.Settings }
function New-WelcomeOption([string]$key) {
    $b = [Windows.Controls.Border]::new(); $b.CornerRadius = 12; $b.Padding = '16,12'; $b.Margin = '0,0,0,8'; $b.BorderThickness = 1.5; $b.Cursor = 'Hand'; $b.Tag = $key
    $on = [bool]$App.WGoals[$key]
    if ($on) { $b.SetResourceReference([Windows.Controls.Border]::BorderBrushProperty, 'AccentBrush'); $b.SetResourceReference([Windows.Controls.Border]::BackgroundProperty, 'ActiveBrush') }
    else { $b.SetResourceReference([Windows.Controls.Border]::BorderBrushProperty, 'LineBrush') }
    $g = [Windows.Controls.Grid]::new()
    foreach ($cw in @('Auto', '*')) { $cd = [Windows.Controls.ColumnDefinition]::new(); $cd.Width = $cw; [void]$g.ColumnDefinitions.Add($cd) }
    $chk = [Windows.Controls.CheckBox]::new(); $chk.Style = $Win.FindResource('Check'); $chk.IsChecked = $on; $chk.Margin = '0,0,14,0'; $chk.IsHitTestVisible = $false; $chk.VerticalAlignment = 'Center'
    $s = [Windows.Controls.StackPanel]::new()
    [void]$s.Children.Add((New-Text (T "wel.g.$key") 15 'TextBrush' 'SemiBold'))
    $d = New-Text (T "wel.g.$key.d") 12 'SubBrush'; $d.Margin = '0,2,0,0'; [void]$s.Children.Add($d)
    [Windows.Controls.Grid]::SetColumn($s, 1); [void]$g.Children.Add($chk); [void]$g.Children.Add($s)
    $b.Child = $g
    $b.Add_MouseLeftButtonUp({ $k = [string]$this.Tag; $App.WGoals[$k] = -not [bool]$App.WGoals[$k]; Build-Welcome })
    return $b
}
function Build-Welcome {
    $p = $UI.WelcomeBody; $p.Children.Clear()
    [void]$p.Children.Add((New-Text (T 'wel.title') 28 'AccentBrush' 'Bold'))
    $st = New-Text ((T 'wel.step') -f $App.WStep, 3) 12 'SubBrush'; $st.Margin = '0,4,0,18'; [void]$p.Children.Add($st)
    switch ($App.WStep) {
        1 {
            [void]$p.Children.Add((New-Text (T 'wel.s1') 17 'TextBrush' 'SemiBold'))
            $l = [Windows.Controls.WrapPanel]::new(); $l.Margin = '0,12,0,14'
            foreach ($lg in $Languages.Keys) {
                $rb = New-Pill $Languages[$lg] $lg 'wlang' ($lg -eq $script:LangCode)
                $rb.Add_Checked({ $App.Settings.lang = [string]$this.Tag; Save-AppSettings $App.Settings; Set-AppLanguage ([string]$this.Tag); Set-AllTexts; Build-Welcome })
                [void]$l.Children.Add($rb)
            }
            [void]$p.Children.Add($l)
            $t = [Windows.Controls.WrapPanel]::new()
            foreach ($th in @('dark', 'synthwave', 'matrix', 'cyberpunk', 'ocean', 'nightclub', 'light')) {
                $rb = New-Pill (T "theme.$th") $th 'wtheme' ($th -eq $App.Settings.theme)
                $rb.Add_Checked({ $App.Settings.theme = [string]$this.Tag; Save-AppSettings $App.Settings; Set-Theme ([string]$this.Tag) })
                [void]$t.Children.Add($rb)
            }
            [void]$p.Children.Add($t)
            $more = New-Text (T 'wel.s1.more') 11 'SubBrush'; $more.Margin = '0,6,0,0'; [void]$p.Children.Add($more)
        }
        2 {
            [void]$p.Children.Add((New-Text (T 'wel.s2') 17 'TextBrush' 'SemiBold'))
            $sp = New-Text (T 'wel.s2.d') 12 'SubBrush'; $sp.Margin = '0,4,0,12'; [void]$p.Children.Add($sp)
            foreach ($k in 'speed', 'clean', 'gaming', 'simple') { [void]$p.Children.Add((New-WelcomeOption $k)) }
        }
        3 {
            [void]$p.Children.Add((New-Text (T 'wel.s3') 17 'TextBrush' 'SemiBold'))
            $lines = @((T 'wel.do.restore'))
            if ($App.WGoals.speed) { $lines += (T 'wel.do.speed') -f @(Get-VisibleTweaks | Where-Object { $_.Recommended -and -not (Get-TweakState $_) }).Count }
            if ($App.WGoals.clean) { $lines += (T 'wel.do.clean') }
            if ($App.WGoals.simple) { $lines += (T 'wel.do.simple') } else { $lines += (T 'wel.do.full') }
            if ($App.WGoals.gaming) { $lines += (T 'wel.do.gaming') }
            foreach ($ln in $lines) { $t = New-Text ('✓  ' + $ln) 14 'TextBrush'; $t.Margin = '0,8,0,0'; [void]$p.Children.Add($t) }
            $safe = New-Text (T 'wel.safe') 12 'GoodBrush'; $safe.Margin = '0,14,0,0'; [void]$p.Children.Add($safe)
        }
    }
    # navigation
    $nav = [Windows.Controls.Grid]::new(); $nav.Margin = '0,24,0,0'
    foreach ($cw in @('Auto', '*', 'Auto')) { $cd = [Windows.Controls.ColumnDefinition]::new(); $cd.Width = $cw; [void]$nav.ColumnDefinitions.Add($cd) }
    $skip = New-Button (T 'wel.skip') 'Secondary'; $skip.Add_Click({ Hide-Welcome }); [void]$nav.Children.Add($skip)
    $right = [Windows.Controls.StackPanel]::new(); $right.Orientation = 'Horizontal'; [Windows.Controls.Grid]::SetColumn($right, 2)
    if ($App.WStep -gt 1) { $back = New-Button (T 'wel.back') 'Secondary'; $back.Margin = '0,0,10,0'; $back.Add_Click({ $App.WStep--; Build-Welcome }); [void]$right.Children.Add($back) }
    if ($App.WStep -lt 3) { $next = New-Button (T 'wel.next') 'Primary'; $next.Add_Click({ $App.WStep++; Build-Welcome }); [void]$right.Children.Add($next) }
    else { $go = New-Button (T 'wel.go') 'Primary'; $go.Add_Click({ Invoke-WelcomeSetup }); [void]$right.Children.Add($go) }
    [void]$nav.Children.Add($right); [void]$p.Children.Add($nav)
}
function Invoke-WelcomeSetup {
    $App.Settings.simple = [bool]$App.WGoals.simple
    Hide-Welcome; Update-MenuMode
    $App.WelcomeChain = @{ Speed = [bool]$App.WGoals.speed; Clean = [bool]$App.WGoals.clean }
    # 1) restore point (the safety net), 2) recommended settings, 3) quick cleanup (asks for confirmation itself)
    Start-Task 'rep.rp.t' 'New-RestorePointCore' @{} {
        param($TK)
        if ($TK.Result) { [void](Add-History 'repair' 'hist.restorepoint') }
        if ($App.WelcomeChain.Speed) { $n = Invoke-RecommendedTweaks; $UI.TxtTweakMsg.Text = (T 'tw.rec.done') -f $n }
        Show-Page 'Home'
        if ($App.WelcomeChain.Clean) { $UI.NavClean.IsChecked = $true; Start-Clean -Defaults }
    }
}

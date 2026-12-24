# John's Toolkit by nmx88 - Gaming mode card on the Home page
# Part of the window code: app\Launcher.ps1 loads every file in app\gui in name order.

function Build-GamingCard {
    $p = $UI.GamingBody; if (-not $p) { return }
    $p.Children.Clear()
    $state = Get-GamingState; $on = [bool]$state
    # head: title + big switch
    $head = [Windows.Controls.StackPanel]::new()
    [void]$head.Children.Add((New-Text (T 'gm.title') 20 'TextBrush' 'Bold'))
    if ($on) {
        $since = ''; try { $since = ([datetime]::Parse("$($state.Since)", [Globalization.CultureInfo]::InvariantCulture)).ToString('t', (Get-LangCulture)) } catch {}
        $st = New-Text ('● ' + ((T 'gm.status.on') -f $since)) 13 'GoodBrush' 'SemiBold'
    } else { $st = New-Text (T 'gm.status.off') 13 'SubBrush' }
    $st.Margin = '0,4,0,0'; [void]$head.Children.Add($st)
    $sw = [Windows.Controls.CheckBox]::new(); $sw.Style = $Win.FindResource('Switch'); $sw.IsChecked = $on
    $sw.ToolTip = T 'gm.title'; $sw.LayoutTransform = [Windows.Media.ScaleTransform]::new(1.35, 1.35)
    $sw.Add_Click({ if ([bool]$this.IsChecked) { Start-GamingOn } else { Start-GamingOff } })
    [void]$p.Children.Add((New-Row $head $sw))
    if ($on) { $UI.GamingCard.SetResourceReference([Windows.Controls.Border]::BorderBrushProperty, 'GoodBrush') }
    else { $UI.GamingCard.SetResourceReference([Windows.Controls.Border]::BorderBrushProperty, 'AccentBrush') }
    if ($App.GmMsg) { $m = New-Text $App.GmMsg 12 'GoodBrush'; $m.Margin = '0,8,0,0'; [void]$p.Children.Add($m) }

    if ($on) {
        $closed = @($state.Closed | Where-Object { $_ })
        if ($closed.Count -gt 0) {
            $t = New-Text ((T 'gm.closedlist') -f (($closed | ForEach-Object { $_.Name }) -join ', ')) 12 'SubBrush'; $t.Margin = '0,10,0,0'; [void]$p.Children.Add($t)
            $re = [Windows.Controls.CheckBox]::new(); $re.Style = $Win.FindResource('Check'); $re.IsChecked = ($App.GmReopen -ne $false)
            $re.Add_Click({ $App.GmReopen = [bool]$this.IsChecked })
            $rt = New-Text (T 'gm.reopen') 13 'TextBrush'; $rt.Margin = '10,0,0,0'; $rt.VerticalAlignment = 'Center'
            $row = [Windows.Controls.StackPanel]::new(); $row.Orientation = 'Horizontal'; $row.Margin = '0,8,0,0'
            [void]$row.Children.Add($re); [void]$row.Children.Add($rt); [void]$p.Children.Add($row)
        }
        $h = New-Text (T 'gm.offhint') 12 'SubBrush'; $h.Margin = '0,8,0,0'; [void]$p.Children.Add($h)
        return
    }
    $w = New-Text (T 'gm.what') 12 'SubBrush'; $w.Margin = '0,10,0,0'; [void]$p.Children.Add($w)
    # background apps that can be closed
    $App.GmApps = @(Get-GamingApps)
    if (-not $App.GmSel) { $App.GmSel = @{} }
    if ($App.GmApps.Count -eq 0) { $n = New-Text (T 'gm.noapps') 12 'SubBrush'; $n.Margin = '0,8,0,0'; [void]$p.Children.Add($n) }
    else {
        $hdr = New-Text (T 'gm.apps') 12 'AccentBrush' 'SemiBold'; $hdr.Margin = '0,12,0,4'; [void]$p.Children.Add($hdr)
        foreach ($a in $App.GmApps) {
            if ($null -eq $App.GmSel[$a.Key]) { $App.GmSel[$a.Key] = [bool]$a.Tick }
            $g = [Windows.Controls.Grid]::new(); $g.Margin = '0,3,0,3'
            foreach ($cw in @('Auto', '*')) { $cd = [Windows.Controls.ColumnDefinition]::new(); $cd.Width = $cw; [void]$g.ColumnDefinitions.Add($cd) }
            $chk = [Windows.Controls.CheckBox]::new(); $chk.Style = $Win.FindResource('Check'); $chk.Tag = $a.Key; $chk.Margin = '0,0,12,0'
            $chk.IsChecked = [bool]$App.GmSel[$a.Key]; $chk.Add_Click({ $App.GmSel[[string]$this.Tag] = [bool]$this.IsChecked })
            $s = [Windows.Controls.StackPanel]::new()
            [void]$s.Children.Add((New-Text ("$($a.Name)   ·   $(Format-Size $a.Mem)") 13 'TextBrush'))
            if ($a.Note) { [void]$s.Children.Add((New-Text (T $a.Note) 11 'SubBrush')) }
            [Windows.Controls.Grid]::SetColumn($s, 1); [void]$g.Children.Add($chk); [void]$g.Children.Add($s); [void]$p.Children.Add($g)
        }
    }
    $hn = New-Text ('↳ ' + (T 'gm.honest')) 11 'Accent2Brush'; $hn.Margin = '0,10,0,0'; [void]$p.Children.Add($hn)
}
function Start-GamingOn {
    $keys = @($App.GmApps | Where-Object { $_ -and $App.GmSel["$($_.Key)"] } | ForEach-Object { $_.Key })
    $names = @($App.GmApps | Where-Object { $keys -contains $_.Key } | ForEach-Object { '• ' + $_.Name })
    $msg = T 'gm.confirm'; if ($names.Count -gt 0) { $msg += "`n`n" + (T 'gm.confirm.close') + "`n" + ($names -join "`n") }
    if (-not (Confirm-Box $msg)) { Build-GamingCard; return }
    $App.GmMsg = ''
    Start-Task 'gm.on' 'Enable-GamingMode $TK.Args.Keys' @{ Keys = $keys } {
        param($TK); $r = $TK.Result
        if ($r -and $r.Ok) {
            $App.GmMsg = '✓ ' + (@($r.Done) -join ' · ')
            [void](Add-History 'gaming' 'hist.gaming.on' @() @{ Type = 'gaming' })
        } elseif ($r -and $r.Why -eq 'already') { $App.GmMsg = '' }
        else { Show-Info (T 'diag.failed') }
        Build-GamingCard
    }
}
function Start-GamingOff {
    $App.GmMsg = ''
    Start-Task 'gm.off' 'Disable-GamingMode $TK.Args.Reopen' @{ Reopen = ($App.GmReopen -ne $false) } {
        param($TK); $r = $TK.Result
        if ($r -and ($r.Ok -or $r.Why -eq 'off')) {
            $App.GmMsg = (T 'gm.off.done'); if ($r.Reopened) { $App.GmMsg += ' · ' + ((T 'gm.reopened') -f $r.Reopened) }
            [void](Add-History 'gaming' 'hist.gaming.off')
        } else { Show-Info (T 'gm.off.partial') }
        Build-GamingCard
    }
}

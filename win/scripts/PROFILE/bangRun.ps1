Set-PSReadLineKeyHandler -Key Enter -BriefDescription BashHistoryExpansion -ScriptBlock {
    param($key, $arg)

    $line = $null
    $cursor = $null

    [Microsoft.PowerShell.PSConsoleReadLine]::GetBufferState(
        [ref]$line,
        [ref]$cursor
    )

    if ($line -match '^!(\S+)\s*$') {
        $term = $Matches[1]

        $historyPath = (Get-PSReadLineOption).HistorySavePath

        if (Test-Path $historyPath) {
            $history = [System.IO.File]::ReadAllLines($historyPath)

            $found = $null

            for ($i = $history.Length - 1; $i -ge 0; $i--) {
                if ($history[$i].StartsWith(
                    $term,
                    [System.StringComparison]::OrdinalIgnoreCase
                )) {
                    $found = $history[$i]
                    break
                }
            }

            if ($null -ne $found) {
                [Microsoft.PowerShell.PSConsoleReadLine]::RevertLine()
                [Microsoft.PowerShell.PSConsoleReadLine]::Insert($found)
                [Microsoft.PowerShell.PSConsoleReadLine]::AcceptLine()
                return
            }

            [Console]::Beep()
            Write-Host "`nNo history entry starts with '$term'." -ForegroundColor Yellow
            [Microsoft.PowerShell.PSConsoleReadLine]::RevertLine()
            return
        }
    }

    [Microsoft.PowerShell.PSConsoleReadLine]::AcceptLine()
}

Set-PSReadLineKeyHandler -Key Tab -BriefDescription HistoryBangComplete -ScriptBlock {
    param($key, $arg)

    $line = $null
    $cursor = $null

    [Microsoft.PowerShell.PSConsoleReadLine]::GetBufferState(
        [ref]$line,
        [ref]$cursor
    )

    if ($line -match '^!(.+)$') {
        $term = $Matches[1].Trim()

        if ($term.Length -gt 0) {
            $historyPath = (Get-PSReadLineOption).HistorySavePath

            if (Test-Path $historyPath) {
                $history = [System.IO.File]::ReadAllLines($historyPath)

                for ($i = $history.Length - 1; $i -ge 0; $i--) {
                    if ($history[$i].StartsWith(
                        $term,
                        [System.StringComparison]::OrdinalIgnoreCase
                    )) {
                        [Microsoft.PowerShell.PSConsoleReadLine]::RevertLine()
                        [Microsoft.PowerShell.PSConsoleReadLine]::Insert($history[$i])
                        return
                    }
                }
            }

            [Console]::Beep()
            return
        }
    }
    [Microsoft.PowerShell.PSConsoleReadLine]::TabCompleteNext()
}
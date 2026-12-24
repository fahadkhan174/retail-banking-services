Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$broker = [System.Collections.Generic.List[object]]::new()
function New-Db { @{ Hold = 'NONE'; Outbox = [System.Collections.Generic.List[object]]::new() } }

# BAD: save, then publish. A crash between the two loses the event for good.
$db = New-Db
$db.Hold = 'HELD'                                   # commit state
# --- process crashes here; publish never runs ---
'dual write : hold={0}, events on broker={1}  <- state and event disagree' -f $db.Hold, $broker.Count

# GOOD: state and outbox row in ONE commit; a poller publishes later.
$db = New-Db
$db.Hold = 'HELD'; $db.Outbox.Add(@{ Id = 1; Type = 'FundsHeld'; Published = $false })
function Invoke-Poller($crashAfterSend) {
    foreach ($row in $db.Outbox.Where({ -not $_.Published })) {
        $broker.Add($row)                           # send first...
        if ($crashAfterSend) { return }             # ...crash before marking published_at
        $row.Published = $true
    }
}
Invoke-Poller $true; Invoke-Poller $false           # first run crashes, restart sends again
'outbox     : hold={0}, events on broker={1}  <- nothing lost, but a duplicate' -f $db.Hold, $broker.Count

# Inbox: record (consumer, event id) together with the effect; skip repeats.
$inbox = [System.Collections.Generic.HashSet[string]]::new(); $applied = 0
foreach ($e in $broker) { if ($inbox.Add("transfer-service|$($e.Id)")) { $applied++ } }
'inbox      : applied {0} of {1} deliveries' -f $applied, $broker.Count

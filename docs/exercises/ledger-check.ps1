Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
# d suffix = exact decimal. A plain 25000.00 would be a double.
function Row($p, $a, $s, $m) { [pscustomobject]@{ Posting = $p; Account = $a; Side = $s; Amount = $m } }
function Total($rows) { $t = 0d; foreach ($r in $rows) { $t += $r.Amount }; $t }

$entries = @(
    Row 'P1' 'SYSTEM_CASH_USD' 'DEBIT'  25000.00d;  Row 'P1' 'ALICE_CHK' 'CREDIT' 25000.00d
    Row 'P2' 'SYSTEM_CASH_USD' 'DEBIT'   5000.00d;  Row 'P2' 'BOB_CHK'   'CREDIT'  5000.00d
)
$holds = @([pscustomobject]@{ Account = 'ALICE_CHK'; Amount = 100.00d; Status = 'HELD' })

foreach ($p in $entries | Group-Object Posting) {
    $d = Total $p.Group.Where({ $_.Side -eq 'DEBIT' }); $c = Total $p.Group.Where({ $_.Side -eq 'CREDIT' })
    '{0}: debits {1} credits {2} -> {3}' -f $p.Name, $d, $c, $(if ($d -eq $c) { 'balanced' } else { 'UNBALANCED' })
}
$sum = 0d
foreach ($a in $entries | Group-Object Account | Sort-Object Name) {
    $ledger = (Total $a.Group.Where({ $_.Side -eq 'CREDIT' })) - (Total $a.Group.Where({ $_.Side -eq 'DEBIT' }))
    $held = Total $holds.Where({ $_.Account -eq $a.Name -and $_.Status -eq 'HELD' })
    $sum += $ledger
    '{0,-16} ledger {1,10:N2}  available {2,10:N2}' -f $a.Name, $ledger, ($ledger - $held)
}
'All ledger balances add up to {0:N2}' -f $sum

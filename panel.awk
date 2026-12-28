BEGIN {
    FS = ","
    phase[2] = "A1"; phase[3] = "B"; phase[4] = "A2"
}
function die(msg) {
    print "panel.csv: " msg > "/dev/stderr"
    bad = 1
    exit 1
}
NR == 1 {
    if ($0 != "phase,alias,elapsed_ms,iop_ok,copy_us_sum,src_surf,src_res,flips,vsync_late,fail,vm_refused,vbl") die("unexpected header")
    next
}
{
    if (NF != 12 || NR > 4 || $1 != phase[NR]) die("expected A1,B,A2 in that order")
    for (i = 2; i <= NF; i++) if ($i !~ /^[0-9]+$/) die("invalid counter")
    k = ($1 == "B") ? 0 : 1
    if ($2 != k) die("unexpected alias")
    n = $6 + $7
    if (!$3 || !$5 || !n || !$12) die("empty sample")
    if ($8 || $10 || $11) die("flips, failures or refused allocations: not a copy-only comparison")
    count[k] += n; usec[k] += $5; ms[k] += $3
    printf "%-2s  copies=%d  ms/copy=%.3f  copies/s=%.1f  late=%d  vbl/s=%.1f  ok=%d\n", $1,n,$5/n/1000,n*1000/$3,$9,$12*1000/$3,$4
}
END {
    if (bad) exit 1
    if (NR != 4) die("missing phases")
    ratio = (count[0]/ms[0]) / (count[1]/ms[1])
    reduction = 1 - (usec[0]/count[0]) / (usec[1]/count[1])
    printf "B vs pooled A: %.2fx copies/s, %.1f%% lower ms/copy\n", ratio,100*reduction
}

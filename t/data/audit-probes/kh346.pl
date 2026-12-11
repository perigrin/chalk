our $n = 1; our $m = 2; { local *n = *m; $n = 9; } print "[$n$m]\n";

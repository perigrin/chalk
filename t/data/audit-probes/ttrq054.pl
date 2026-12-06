use feature 'state'; for my $i (1 .. 3) { state $n = 0; $n += $i; print $n } print "\n";

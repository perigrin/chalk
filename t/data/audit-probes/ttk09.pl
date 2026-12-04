my %memo; sub mfib { my $n = shift; $memo{$n} //= $n < 2 ? $n : mfib($n - 1) + mfib($n - 2) } print mfib(50), " ", scalar(keys %memo), "\n";

my %memo; sub fib { my $n = shift; return $memo{$n} //= $n < 2 ? $n : fib($n - 1) + fib($n - 2) } print fib(40), " ", scalar(keys %memo), "\n";

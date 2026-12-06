use feature 'state'; sub fib { state %m; my $n = shift; $m{$n} //= $n < 2 ? $n : fib($n - 1) + fib($n - 2) } print fib(30), "\n";

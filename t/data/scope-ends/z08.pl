use v5.42; no warnings;
sub nf { scalar grep { -e "/proc/self/fd/$_" } 0..80 } my $P = "/tmp/t2-scope-z08"; my $b = nf(); sub f ($n) { open(my $o, ">", "$P$n"); return $n ? f($n-1) : nf() - $b } print f(3), nf() - $b; eval { open(my $q, ">", $P); die "x\n" }; print nf() - $b, "\n";

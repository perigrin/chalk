use v5.42; no warnings;
sub nf { scalar grep { -e "/proc/self/fd/$_" } 0..80 } my $P = "/tmp/t2-scope-z08"; my $b = nf(); { open(my $q, ">", $P); print $q "x"; } print nf() - $b, "\n";

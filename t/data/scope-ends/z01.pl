use v5.42; no warnings;
sub nf { scalar grep { -e "/proc/self/fd/$_" } 0..80 } my $P = "/tmp/t2-scope-z01"; my $b = nf(); { open(my $o, ">", $P); print $o "a"; print nf() - $b; } print nf() - $b, "\n";

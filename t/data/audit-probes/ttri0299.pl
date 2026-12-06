use strict; sub f { } my $n = [1, 2]; ($n->[0], $n->[1]) = (1, 2); print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

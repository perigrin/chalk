use strict; sub f { } my $n = [1, 2]; local $n->[0] = 1; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

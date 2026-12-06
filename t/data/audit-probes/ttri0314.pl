use strict; sub f { } my $n = [1, 2]; my $c = defined $n->[0]; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

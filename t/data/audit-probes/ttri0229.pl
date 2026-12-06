use strict; sub f { } my $n = [1, 2]; my $c = delete $n->[0]; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

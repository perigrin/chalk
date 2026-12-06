use strict; sub f { } my $n = undef; my $c = $n->[0][0]; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

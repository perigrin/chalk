use strict; sub f { } my $n = 5; my $c = scalar(%$n); print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

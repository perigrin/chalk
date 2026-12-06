use strict; sub f { } my $n = \[1]; my $c = scalar(%$n); print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

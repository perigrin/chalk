use strict; sub f { } my $n = undef; my $c = lc(@$n); print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

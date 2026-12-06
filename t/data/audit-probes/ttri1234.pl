use strict; sub f { } my $n = 5; my $c = lc(@$n); print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

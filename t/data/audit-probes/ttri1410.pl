use strict; sub f { } my $n = \[1]; my $c = lc(@$n); print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

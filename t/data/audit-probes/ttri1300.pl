use strict; sub f { } my $n = \[1]; my @c = splice(@$n, 0, 1); print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

use strict; sub f { } my $n = bless([1], "K"); my $c = lc(@$n); print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

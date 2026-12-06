use strict; sub f { } my $n = bless([1], "K"); @$n[0, 1] = (1, 2); print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

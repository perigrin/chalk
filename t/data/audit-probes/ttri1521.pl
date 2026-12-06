use strict; sub f { } my $n = bless([1], "K"); @$n = (1); print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

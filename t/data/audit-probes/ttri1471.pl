use strict; sub f { } my $n = bless([1], "K"); my $c = pop @$n; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

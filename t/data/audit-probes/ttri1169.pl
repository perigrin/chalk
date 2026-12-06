use strict; sub f { } my $n = 5; @$n = (1); print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

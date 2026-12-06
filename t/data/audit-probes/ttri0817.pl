use strict; sub f { } my $n = undef; @$n = (1); print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

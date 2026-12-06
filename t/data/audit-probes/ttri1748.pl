use strict; sub f { } my $n = qr/x/; local @$n[0] = (1); print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

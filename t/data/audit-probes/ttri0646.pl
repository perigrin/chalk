use strict; sub f { } my $n = sub { 7 }; @$n[0, 1] = (1, 2); print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

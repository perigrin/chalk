use strict; sub f { } my $n = sub { 7 }; @$n = (1); print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

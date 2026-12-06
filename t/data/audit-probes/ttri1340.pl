use strict; sub f { } my $n = \[1]; f($n->{a}); print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

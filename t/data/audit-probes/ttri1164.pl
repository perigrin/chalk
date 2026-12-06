use strict; sub f { } my $n = 5; f($n->{a}); print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

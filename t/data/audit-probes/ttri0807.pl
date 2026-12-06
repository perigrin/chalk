use strict; sub f { } my $n = undef; f(%$n); print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

use strict; sub f { } my $n = undef; local $n->{a} = 1; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

use strict; sub f { } my $n = undef; my $c = defined $n->{a}; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

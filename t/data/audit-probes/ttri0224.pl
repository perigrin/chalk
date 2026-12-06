use strict; sub f { } my $n = [1, 2]; my $c = exists $n->{a}; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

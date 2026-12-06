use strict; sub f { } my $n = qr/x/; my $c = delete $n->{a}; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

use strict; sub f { } my $n = qr/x/; my $c = keys %$n; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

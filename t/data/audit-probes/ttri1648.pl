use strict; sub f { } my $n = qr/x/; my $c = shift @$n; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

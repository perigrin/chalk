use strict; sub f { } my $n = qr/x/; f($$n); print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

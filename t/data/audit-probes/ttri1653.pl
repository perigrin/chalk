use strict; sub f { } my $n = qr/x/; my @c = reverse @$n; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

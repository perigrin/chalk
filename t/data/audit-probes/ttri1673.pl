use strict; sub f { } my $n = qr/x/; my @c = map { $_ } @$n; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

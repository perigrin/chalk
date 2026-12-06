use strict; sub f { } my $n = qr/x/; my @c = delete @$n[0]; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

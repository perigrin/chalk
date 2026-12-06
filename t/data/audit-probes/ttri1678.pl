use strict; sub f { } my $n = qr/x/; my @c = grep { 1 } @$n{"a"}; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

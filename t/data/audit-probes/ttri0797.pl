use strict; sub f { } my $n = undef; my @c = map { $_ } @$n[0]; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

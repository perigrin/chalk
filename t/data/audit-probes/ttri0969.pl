use strict; sub f { } my $n = "name"; my @c = map { $_ } @$n; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

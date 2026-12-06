use strict; sub f { } my $n = "name"; my @c = reverse @$n; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

use strict; sub f { } my $n = "name"; my @c = grep { 1 } @$n{"a"}; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

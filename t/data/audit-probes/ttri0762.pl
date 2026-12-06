use strict; sub f { } my $n = undef; my @c = delete @$n{"a"}; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

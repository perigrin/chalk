use strict; sub f { } my $n = undef; my @c = @$n{"a", "b"}; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

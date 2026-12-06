use strict; sub f { } my $n = \[1]; my @c = @$n{"a", "b"}; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

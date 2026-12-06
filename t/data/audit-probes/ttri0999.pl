use strict; sub f { } my $n = "name"; @$n{"a", "b"} = (1, 2); print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

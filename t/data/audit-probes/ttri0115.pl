use strict; sub f { } my $n = {a => 1}; @$n{"a", "b"} = (1, 2); print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

use strict; sub f { } my $n = qr/x/; @$n{"a", "b"} = (1, 2); print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

use strict; sub f { } my $n = \"s"; local @$n{"a"} = (1); print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

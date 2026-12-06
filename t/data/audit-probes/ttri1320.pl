use strict; sub f { } my $n = \[1]; for my $e (@$n{"a"}) { }; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

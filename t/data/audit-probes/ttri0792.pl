use strict; sub f { } my $n = undef; for my $e (@$n{"a"}) { }; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

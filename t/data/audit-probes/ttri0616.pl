use strict; sub f { } my $n = sub { 7 }; for my $e (@$n{"a"}) { }; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

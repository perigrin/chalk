use strict; sub f { } my $n = "name"; for my $e (@$n) { }; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

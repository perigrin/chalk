use strict; sub f { } my $n = {a => 1}; for my $e (@$n) { }; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

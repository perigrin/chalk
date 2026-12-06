use strict; sub f { } my $n = {a => 1}; if (%$n) { }; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

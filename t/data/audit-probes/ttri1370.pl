use strict; sub f { } my $n = \[1]; if (@$n) { }; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

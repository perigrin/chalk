use strict; sub f { } my $n = {a => 1}; my $c = shift @$n; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

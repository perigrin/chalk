use strict; sub f { } my $n = \"s"; unshift @$n, 1; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

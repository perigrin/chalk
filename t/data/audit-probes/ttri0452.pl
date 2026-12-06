use strict; sub f { } my $n = \"s"; f(@$n{"a"}); print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

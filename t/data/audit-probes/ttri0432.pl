use strict; sub f { } my $n = \"s"; my $c = "$$n{a}"; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

use strict; sub f { } my $n = \"s"; my $c = "@$n[0]"; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

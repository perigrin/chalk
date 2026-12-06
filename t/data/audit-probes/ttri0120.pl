use strict; sub f { } my $n = {a => 1}; $n->{a} .= "x"; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

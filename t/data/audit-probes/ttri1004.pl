use strict; sub f { } my $n = "name"; $n->{a} .= "x"; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

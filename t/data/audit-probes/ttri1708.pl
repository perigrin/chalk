use strict; sub f { } my $n = qr/x/; $n->{a} .= "x"; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

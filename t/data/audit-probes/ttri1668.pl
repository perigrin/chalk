use strict; sub f { } my $n = qr/x/; for my $e (@$n) { }; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

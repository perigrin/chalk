use strict; sub f { } my $n = [1, 2]; for my $e (@$n[0, 1]) { }; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

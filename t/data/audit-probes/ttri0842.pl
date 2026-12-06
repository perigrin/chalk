use strict; sub f { } my $n = undef; if (@$n) { }; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

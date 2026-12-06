use strict; sub f { } my $n = sub { 7 }; if (@$n) { }; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

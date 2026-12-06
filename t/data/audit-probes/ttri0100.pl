use strict; sub f { } my $n = {a => 1}; f($$n); print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

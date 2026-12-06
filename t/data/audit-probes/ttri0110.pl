use strict; sub f { } my $n = {a => 1}; %$n = (a => 1); print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

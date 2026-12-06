use strict; sub f { } my $n = {a => 1}; my %c = %$n[0, 1]; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

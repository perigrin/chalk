use strict; sub f { } my $n = {a => 1}; my @c = delete @$n[0]; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

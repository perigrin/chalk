use strict; sub f { } my $n = 5; my @c = delete @$n{"a"}; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

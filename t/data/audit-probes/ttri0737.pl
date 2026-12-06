use strict; sub f { } my $n = undef; my @c = $n->@*; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

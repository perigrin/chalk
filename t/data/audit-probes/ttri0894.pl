use strict; sub f { } my $n = "name"; my @c = $n->@{"a"}; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

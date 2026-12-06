use strict; sub f { } my $n = bless([1], "K"); my @c = delete @$n{"a"}; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

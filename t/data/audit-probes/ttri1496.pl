use strict; sub f { } my $n = bless([1], "K"); for my $e (@$n{"a"}) { }; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

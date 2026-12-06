use strict; sub f { } my $n = bless([1], "K"); if (@$n) { }; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

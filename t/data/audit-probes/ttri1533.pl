use strict; sub f { } my $n = bless([1], "K"); my $v = eval { ($n->[0], $n->[1]) = (1, 2); 1 }; print defined $v ? "v" : "died", " ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

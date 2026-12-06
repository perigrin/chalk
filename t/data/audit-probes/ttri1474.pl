use strict; sub f { } my $n = bless([1], "K"); my $v = eval { my @c = splice(@$n, 0, 1); 1 }; print defined $v ? "v" : "died", " ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

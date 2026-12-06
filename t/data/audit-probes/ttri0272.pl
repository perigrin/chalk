use strict; sub f { } my $n = [1, 2]; my $v = eval { f(@$n{"a"}); 1 }; print defined $v ? "v" : "died", " ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

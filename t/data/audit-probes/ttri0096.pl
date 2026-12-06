use strict; sub f { } my $n = {a => 1}; my $v = eval { f(@$n{"a"}); 1 }; print defined $v ? "v" : "died", " ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

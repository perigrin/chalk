use strict; sub f { } my $n = sub { 7 }; my $v = eval { @$n{"a", "b"} = (1, 2); 1 }; print defined $v ? "v" : "died", " ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

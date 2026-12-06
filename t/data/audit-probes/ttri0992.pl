use strict; sub f { } my $n = "name"; my $v = eval { %$n = (a => 1); 1 }; print defined $v ? "v" : "died", " ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

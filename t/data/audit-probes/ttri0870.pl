use strict; sub f { } my $n = undef; my $v = eval { my $c = wantarray ? @$n : $n->[0]; 1 }; print defined $v ? "v" : "died", " ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

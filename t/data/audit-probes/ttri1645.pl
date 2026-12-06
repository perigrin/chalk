use strict; sub f { } my $n = qr/x/; my $v = eval { my $c = pop @$n; 1 }; print defined $v ? "v" : "died", " ", ref($n) || (defined $n ? "plain" : "undef"), "\n";

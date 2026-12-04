use strict; my $n = {a => 1}; my $v = eval { my @c = map { $_ } @$n[0]; 1 }; print defined $v ? "v" : "died", "\n";

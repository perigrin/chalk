use strict; my $n; my $v = eval { push @$n, 1; scalar @$n }; print defined $v ? "v$v" : "died", "\n";

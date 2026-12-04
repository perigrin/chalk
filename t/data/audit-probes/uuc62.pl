use strict; my $n; my $v = eval { for (@$n) { } 1 }; print defined $v ? "v" : "died", ref $n, "\n";

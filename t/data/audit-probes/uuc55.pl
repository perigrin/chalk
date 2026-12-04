use strict; my $n = "x"; our @x = (5); my $v = eval { scalar @$n }; print defined $v ? "v" : "died", "\n";

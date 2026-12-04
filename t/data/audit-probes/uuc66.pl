use strict; my $n; my $v = eval { my $c = exists $n->{a}{b}; 1 }; print defined $v ? "v" : "died", join(",", keys %$n), "\n";

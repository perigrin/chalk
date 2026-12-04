use strict; my $n = "name"; my $v = eval { my %c = %$n; 1 }; print defined $v ? "v" : "died", "\n";

use strict; my $n = bless [1], "K"; my $v = eval { my %c = %$n; 1 }; print defined $v ? "v" : "died", "\n";

use strict; my $n = "str"; my $v = eval { my @c = @$n; 1 }; print defined $v ? "v" : "died", "\n";

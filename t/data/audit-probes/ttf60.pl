use strict; my $n = {a => 1}; my $v = eval { my $c = pop @$n; 1 }; print defined $v ? "v" : "died", "\n";

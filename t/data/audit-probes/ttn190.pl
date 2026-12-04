use strict; my $n = {a => 1}; my $v = eval { my $c = join ",", @$n[0]; 1 }; print defined $v ? "v" : "died", "\n";

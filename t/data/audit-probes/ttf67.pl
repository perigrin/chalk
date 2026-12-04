use strict; my $n = {a => 1}; my $v = eval { my $c = @$n ? 1 : 0; 1 }; print defined $v ? "v" : "died", "\n";

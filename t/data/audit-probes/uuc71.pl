use strict; my $n = {}; my $v = eval { $n->(); 1 }; print defined $v ? "v" : "died", "\n";

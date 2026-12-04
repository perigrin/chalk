use strict; my $n; my $v = eval { my $c = $n->[0]; 1 }; print defined $v ? "v" : "died", defined $n ? "viv" : "undef", "\n";

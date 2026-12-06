use strict; my $n = {a => 1}; my $r = eval { \@$n[0] }; print $@ ? "died" : "v", "\n";

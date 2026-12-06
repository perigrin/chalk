use strict; my $n = {a => 1}; my $i = 0; my @c = eval { @$n[$i] }; print $@ ? "died" : "v", "\n";

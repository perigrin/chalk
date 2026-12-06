use strict; my $n = {a => 1}; my @i = (0, 1); my @c = eval { @$n[@i] }; print $@ ? "died" : "v", "\n";

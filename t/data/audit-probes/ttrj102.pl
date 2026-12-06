use strict; my $n = {a => 1}; eval { @$n[0] = (5) }; print $@ ? "died" : "v", "\n";

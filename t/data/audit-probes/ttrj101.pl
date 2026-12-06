use strict; my $n = {a => 1}; my ($c) = eval { (@$n[0])[0] }; print $@ ? "died" : "v", "\n";

use strict; my $n = {a => 1}; my @c = eval { @{$n}[0 .. 1] }; print $@ ? "died" : "v", "\n";

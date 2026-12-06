use strict; my $n = [[1]]; my @c = eval { @{$n->[0]}{"a"} }; print $@ ? "died" : "v", "\n";

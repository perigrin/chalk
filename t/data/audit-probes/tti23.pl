my @stack = (1); my $s = ""; while (@stack) { my $n = pop @stack; $s .= $n; push @stack, $n * 2, $n * 2 + 1 if $n < 4 } print "$s\n";

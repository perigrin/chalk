my @st = (1); my $x = 0; for (1 .. 3) { my $top = pop @st; $x += $top; push @st, $top + 1, $top + 2 } print "$x @st\n";

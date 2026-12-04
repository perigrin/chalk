my @x = (1, 2); my $s = "@{[ (grep { 1 } @x), ($x[0] = 9) ]}"; print "$s\n";

my @x = (1, 2); my $s = "@{[ @x, ($x[0] = 9) ]}"; print "$s\n";

my @x = (1, 2); my $s = "@{[ (map { $_ } @x), ($x[0] = 9) ]}"; print "$s\n";

my @x = (3, 1, 2); my $s = "@{[ (sort { $a <=> $b } @x), ($x[1] = 9) ]}"; print "$s\n";

my @x = (1, 2); my $i = 0; my $s = "@{[ $x[$i], ($x[0] = 9) ]}"; print "$s\n";

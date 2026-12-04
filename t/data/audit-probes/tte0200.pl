my @x = (1, 2); my $s = "@{[ $x[0], (unshift(@x, 9)) ]}"; print "$s\n";

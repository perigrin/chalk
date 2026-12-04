my @x = (1, 2); my $s = "@{[ $x[-1], (push(@x, 9)) ]}"; print "$s\n";

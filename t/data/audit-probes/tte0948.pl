my @x = (1, 2); my $s = "@{[ pop(@x), (push(@x, 9)) ]}"; print "$s\n";

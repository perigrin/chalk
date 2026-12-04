my @x = (1, 2); my $s = "@{[ $#x, (push(@x, 9)) ]}"; print "$s\n";

my @x = (1, 2); my $s = "@{[ scalar(@x), (push(@x, 9)) ]}"; print "$s\n";

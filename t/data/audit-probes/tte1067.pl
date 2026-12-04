my $x = 1; my $s = "@{[ $x, (do { $_ = 9 for $x; 0 }) ]}"; print "$s\n";

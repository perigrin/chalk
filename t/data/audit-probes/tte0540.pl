my $x = 1; my $s = "@{[ do { $x }, ($x = 9) ]}"; print "$s\n";

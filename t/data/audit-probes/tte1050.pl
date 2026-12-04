my $x = 1; my $y = 5; my $s = "@{[ $x, (($x, $y) = ($y, $x)) ]}"; print "$s\n";

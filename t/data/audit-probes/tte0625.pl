my $x = 1; my $s = "@{[ ($x += 1), ($x = 9) ]}"; print "$s\n";

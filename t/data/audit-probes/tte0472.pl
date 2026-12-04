my $x = 1; my $z = 0; my $s = "@{[ ($z ? 0 : $x), ($x = 9) ]}"; print "$s\n";

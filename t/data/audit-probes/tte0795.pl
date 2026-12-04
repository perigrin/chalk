my @x = (1, 2); my $r = \@x; my $s = "@{[ $$r[0], ($x[0] = 9) ]}"; print "$s\n";

my $x = 1; my $r = \$x; my $s = "@{[ $$r, ($x = 9) ]}"; print "$s\n";

my $x = 1; my $r = \$x; my $s = "@{[ $x, ($$r = 9) ]}"; print "$s\n";

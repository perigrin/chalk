my $x = 1; my @q = (\$x); my $s = "@{[ ${$q[0]}, ($x = 9) ]}"; print "$s\n";

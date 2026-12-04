my $x = 1; my $cf = sub { $x }; my $s = "@{[ $cf->(), ($x = 9) ]}"; print "$s\n";

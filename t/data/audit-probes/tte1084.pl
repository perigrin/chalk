my $x = 1; sub w { $_[0] = 9 } my $s = "@{[ $x, (w($x)) ]}"; print "$s\n";

my $r = {a => 1}; my $s = "@{[ $r->{a}, ($r->{a} = 9) ]}"; print "$s\n";

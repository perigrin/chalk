my %h = (a => 1, b => 2); my $s = "@{[ delete $h{a}, ($h{a} = 9) ]}"; print "$s\n";

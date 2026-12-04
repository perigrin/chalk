my %h = (a => 1); my $s = "@{[ $h{a}, ($h{a} = 9) ]}"; print "$s\n";

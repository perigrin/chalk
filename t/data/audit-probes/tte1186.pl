my %h = (a => {b => 1}); my $s = "@{[ $h{a}{b}, ($h{a}{b} = 9) ]}"; print "$s\n";

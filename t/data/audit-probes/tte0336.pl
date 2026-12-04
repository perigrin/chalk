my %h = (a => 1); my $s = "@{[ %h, ($h{a} = 9) ]}"; print "$s\n";

my $x = 0; my $s = "@{[ $x, ($x ||= 5) ]}"; print "$s\n";

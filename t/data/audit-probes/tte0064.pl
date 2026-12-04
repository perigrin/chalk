my $x = "ab"; my $s = "@{[ $x, ($x =~ s/a/Q/) ]}"; print "$s\n";

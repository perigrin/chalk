my $x = "a\n"; print join(",", grep { chomp $x; 1 } $x), "\n";

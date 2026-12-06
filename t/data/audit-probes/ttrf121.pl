my $x = "ab"; print join(",", grep { $x =~ s/a/z/; 1 } $x), "\n";

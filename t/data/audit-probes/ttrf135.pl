my $x = "ab"; print join(",", grep { $x =~ tr/a/z/; 1 } $x), "\n";

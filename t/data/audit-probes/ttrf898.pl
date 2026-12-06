my $x = 1; print join(",", grep { undef $x if @_ > 0; 1 } $x), "\n";

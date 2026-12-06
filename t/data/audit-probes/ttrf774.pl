my $x = {k => 1}; print join(",", grep { undef $x->{k}; 1 } $x->{k}), "\n";

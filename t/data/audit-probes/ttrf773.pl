my $x = {k => 1}; print join(",", map { undef $x->{k}; $_ // "u" } $x->{k}), "\n";

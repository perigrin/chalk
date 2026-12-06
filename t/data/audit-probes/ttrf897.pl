my $x = 1; print join(",", map { undef $x if @_ > 0; $_ // "u" } $x), "\n";

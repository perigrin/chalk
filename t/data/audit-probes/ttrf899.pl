my $x = 1; for ($x) { undef $x if @_ > 0; print $_ // "u", "\n" }

my $x = 1; for ($x) { sub { $x = 9 }->(); print $_ // "u", "\n" }

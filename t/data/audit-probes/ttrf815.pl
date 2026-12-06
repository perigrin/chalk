my $x = 1; for ($x) { { local $_ = 5; $x = $_ }; print $_ // "u", "\n" }

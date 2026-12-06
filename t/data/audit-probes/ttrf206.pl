my $x = 1; for ($x) { $x ||= 9; $x &&= 8; print $_ // "u", "\n" }

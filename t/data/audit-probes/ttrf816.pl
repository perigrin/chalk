my $x = 1; for my $e ($x) { { local $_ = 5; $x = $_ }; print $e // "u", "\n" }

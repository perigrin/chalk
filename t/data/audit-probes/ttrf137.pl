my $x = "ab"; for my $e ($x) { $x =~ tr/a/z/; print $e // "u", "\n" }

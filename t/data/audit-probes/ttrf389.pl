my $x = 1; sub st { undef $x } for my $e ($x) { st(); print $e // "u", "\n" }

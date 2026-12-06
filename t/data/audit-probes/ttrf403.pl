my $x = 1; sub st { $_[0] = 9 } for my $e ($x) { st($x); print $e // "u", "\n" }

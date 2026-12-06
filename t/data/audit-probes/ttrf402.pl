my $x = 1; sub st { $_[0] = 9 } for ($x) { st($x); print $_ // "u", "\n" }

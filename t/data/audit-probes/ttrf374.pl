my $x = 1; sub st { $x = 9 } for ($x) { st(); print $_ // "u", "\n" }

my $x = 1; sub st { undef $x } for ($x) { st(); print $_ // "u", "\n" }

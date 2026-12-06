my $x = 1; my $rx = \$x; package O { sub m { shift; undef $x; join ",", map { $_ // "u" } @_ } } print O->m($$rx), "\n";

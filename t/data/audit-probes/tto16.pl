use v5.36; my $x = 1; my $g = sub ($a) { undef $x; $a // "u" }; say $g->($x);

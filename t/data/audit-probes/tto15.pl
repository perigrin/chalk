my $x = 1; my $o = bless {}, "P"; sub P::g { undef $x; $_[1] // "u" } print $o->g($x), "\n";

use v5.38; my $o = bless {}, "P"; sub P::m($s, $x ||= 5) { $x } say $o->m(0), $o->m(2), $o->m;

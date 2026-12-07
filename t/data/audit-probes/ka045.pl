package P { sub new { bless {}, shift } sub hi { "hi" } sub lo { "lo" } } package main; my $o = P->new; print join(",", map { $o->$_() } qw(hi lo)), "\n";

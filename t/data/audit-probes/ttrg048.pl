package P; sub new { bless {}, shift } sub m { 1 } package main; my $o = P->new; my $p = P->new; print $o->can("m") == $p->can("m") ? "same" : "diff", "\n";

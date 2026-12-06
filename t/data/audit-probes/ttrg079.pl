package P; sub new { bless {}, shift } sub self { $_[0] } package main; my $o = P->new; print $o == $o->self ? "same" : "diff", "\n";

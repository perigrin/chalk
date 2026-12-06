package O; sub new { bless {v => 1}, shift } sub v :lvalue { $_[0]{v} } package main; my $o = O->new; $o->v = 5; $o->v++; $o->v *= 2; print $o->v, "\n";

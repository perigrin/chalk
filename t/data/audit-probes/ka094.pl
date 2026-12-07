package W { sub new { bless {}, shift } sub w { wantarray ? "L" : "S" } } package main; my $o = W->new; my @r = map { $o->w } 1 .. 2; my $x = $o->w; print "@r $x\n";

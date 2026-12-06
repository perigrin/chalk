package P; sub new { bless {v => $_[1]}, $_[0] } sub v { $_[0]{v} } package main; my @o = sort { $a->v <=> $b->v } map { P->new($_) } 3, 1, 2; print join(",", map { $_->v } @o), "\n";

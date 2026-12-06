sub lst(@) { scalar @_ } sub sc($) { $_[0] } my @a = (1, 2, 3); print lst(@a), sc(@a), &sc(@a), "\n";

use v5.38; package Q { my $next = 1; sub new { bless { id => $next++ }, shift } sub id { $_[0]{id} } } say join ",", map { Q->new->id } 1..3;

package K; my $count = 0; sub new { $count++; bless {id => $count}, shift } sub count { $count } package main; K->new for 1 .. 3; my $o = K->new; print K->count, $o->{id}, K::count(), "\n";

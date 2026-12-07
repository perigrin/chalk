package C { sub new { bless {}, shift } sub items { (4, 5, 6) } } package main; my $c = C->new; my $n = () = $c->items; my @i = $c->items; print "$n $i[-1] ", scalar(my @t = $c->items), "\n";

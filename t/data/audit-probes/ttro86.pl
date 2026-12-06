package K; sub new { bless {}, shift } sub m { "m" } package main; my $o = K->new; my $m = "m"; my $c = "K"; print $o->$m, $c->new->m, K::->new->m, "K"->can("m")->($o), "\n";

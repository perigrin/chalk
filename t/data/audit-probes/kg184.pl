package O { sub new { bless {}, shift } sub m { $_[1] .= '!'; 'm' } } my $o = O->new; my $n = 'm'; my @a = ('ab', 'cd'); for my $e (@a) { print $o->$n($e); print "[$e]" } print "[@a]\n";

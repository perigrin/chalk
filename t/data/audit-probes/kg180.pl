package O { sub new { bless {}, shift } sub m { $_[1] .= '!'; 'm' } } my $o = O->new; my @a = ('ab', 'cd'); for my $e (@a) { print $o->m($e); print "[$e]" } print "[@a]\n";

package O { sub new { bless {}, shift } sub m { $_[2] .= '!'; "<$_[1]>" } } my $o = O->new; my @a = ('ab', 'cd'); for my $e (@a) { print $o->m($e, $e); print "[$e]" } print "[@a]\n";

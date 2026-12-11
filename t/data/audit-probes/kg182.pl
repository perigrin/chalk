package O { sub new { bless {}, shift } sub m { $_[1] .= '!'; 'm' } } my $o = O->new; my %h = (ab => 'x'); my @a = ('ab'); for my $e (@a) { print $o->m($h{$e}); print "[$h{$e}]" } print "[$h{ab}]\n";

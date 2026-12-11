package O { sub new { bless {}, shift } sub m { $_[1] .= '!'; 'm' } } my $o = O->new; my %h = (a => 'ab', b => 'cd'); for my $e (@h{qw(a b)}) { print $o->m($e); print "[$e]" } print "[$h{a}$h{b}]\n";

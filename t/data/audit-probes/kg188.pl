package O { sub new { bless { v => 'o' }, shift } sub v { $_[0]{v} } } my $o = O->new; my @a = ('ab'); for my $e (@a) { print "<@{[ $o->v ]}$e>"; $e .= '!'; print "[$e]" } print "[@a]\n";

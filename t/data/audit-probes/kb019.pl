package A { sub new { bless { v => 7 }, shift } sub get { $_[0]{v} } } my $o = A->new; my $c = $o->can('get'); print $o->$c, " ", (A->can('nope') ? 'y' : 'n'), "\n";

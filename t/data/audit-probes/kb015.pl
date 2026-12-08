package A { sub new { bless { v => 1 }, shift } sub get { $_[0]{v} } sub set { $_[0]{v} = $_[1]; $_[0] } } my $o = A->new; my $m = 'set'; $o->$m(5); my $g = 'get'; print $o->$g, "\n";

package A { sub new { bless { v => 1 }, shift } sub get { $_[0]{v} } sub set { $_[0]{v} = $_[1]; $_[0] } } my $o = A->new; $o->set(2)->set($o->get + 3); print $o->get, "\n";

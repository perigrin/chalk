package A { sub new { bless { v => 3 }, shift } sub get { $_[0]{v} } } my $o = A->new; my $cr = \&A::get; print $o->$cr(), "\n";

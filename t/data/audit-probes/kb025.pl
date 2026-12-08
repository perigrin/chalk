package A { sub new { bless { v => 2 }, shift } sub dbl { $_[0]{v} *= 2 } } my $o = A->new; my $f = 'dbl'; $o->$f for 1 .. 3; print $o->{v}, "\n";

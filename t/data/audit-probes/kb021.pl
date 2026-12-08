package A { sub new { bless { v => 1 }, shift } sub add { $_[0]{v} += $_[1]; $_[0]{v} } } my $o = A->new; my $m = 'add'; my $r = $o->$m($o->{v} + 1); print "$r $o->{v}\n";

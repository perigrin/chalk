package A { sub new { bless { n => 0 }, shift } sub tick { $_[0]{n}++ } } my $o = A->new; my $s = 0; for (1 .. 4) { $s += $o->tick } print "$s $o->{n}\n";

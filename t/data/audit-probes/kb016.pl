package A { sub new { bless { a => 1, b => 2 }, shift } sub a { $_[0]{a} } sub b { $_[0]{b} } } my $o = A->new; my $t = 0; for my $m (qw(a b a)) { $t += $o->$m() } print "$t\n";

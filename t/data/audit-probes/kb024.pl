package A { sub new { bless {}, shift } sub x { 'X' } sub y { 'Y' } } my %d = (one => 'x', two => 'y'); my $o = A->new; print join('', map { my $m = $d{$_}; $o->$m } qw(one two one)), "\n";

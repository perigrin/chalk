package Sc; sub new { my $v = $_[1]; bless \$v, $_[0] } sub get { ${$_[0]} } sub set { ${$_[0]} = $_[1]; $_[0] } package main; my $o = Sc->new(5); print $o->get, $o->set(7)->get, $$o, "\n";

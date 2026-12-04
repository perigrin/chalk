my $o = bless {v => 1}, "O"; sub O::v { $_[0]{v} } sub c { $o->{v} = 9; "c" } my $s = $o->v . "," . c(); print "$s\n";

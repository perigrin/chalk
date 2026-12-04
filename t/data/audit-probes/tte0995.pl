my $o = bless {v => 1}, "O"; sub O::v { $_[0]{v} } sub c { $o->{v} = 9; "c" } print sprintf("%s|%s", $o->v, c()), "\n";

my $o = bless {v => 1}, "O"; sub O::v { $_[0]{v} } sub c { $o->{v} = 9; "c" } my @o; for my $e ($o->v, c()) { push @o, $e // "u" } print "@o\n";

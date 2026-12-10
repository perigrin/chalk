my $r = [1, 2]; for (@$r) { $_ = $_ * $_ } my $h = { x => 3 }; $_++ for values %$h; print "@$r $h->{x}\n";

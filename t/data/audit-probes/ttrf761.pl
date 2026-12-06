my $x = {k => 1}; for ($x->{k}) { $x->{k} = 9; print $_ // "u", "\n" }

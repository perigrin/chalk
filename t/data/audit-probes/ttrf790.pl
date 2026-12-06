my $x = {k => [1]}; for my $e ($x->{k}[0]) { $x->{k}[0] = 9; print $e // "u", "\n" }

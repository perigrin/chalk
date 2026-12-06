my $x = {k => 1}; for my $e ($x->{k}) { undef $x->{k}; print $e // "u", "\n" }

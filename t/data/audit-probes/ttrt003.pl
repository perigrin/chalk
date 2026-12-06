my %x = (k => 1); sub d { delete $x{k} } for my $e (values %x) { d(); print $e // "u", "\n" }

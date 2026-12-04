use v5.38; my $f = sub ($x, $y = 2) { $x * $y }; say $f->(3), $f->(3, 3); my @l = map { $f->($_) } 1..2; say "@l";

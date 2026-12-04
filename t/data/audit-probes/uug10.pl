use v5.38; my ($a, $b, $c) = (1, 2, 3); say "asc" if $a < $b < $c; say "ne" if $a != $b != $c; say "s" if "a" lt "b" le "b"; my @r = map { 0 <= $_ < 2 ? "y" : "n" } -1..2; say "@r";

use v5.38; my $x = 5; if (1 < $x < 10) { say "a" } else { say "b" } unless (1 < $x < 4) { say "c" } say "d" if 1 < $x && $x < 10; say "e" if !(10 < $x < 20);

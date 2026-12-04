use v5.36; say "a", "b"; say for 1..2; my @l = (1, 2); say @l; say "@l"; { local $, = ","; say @l; } { local $\ = "X"; say "y"; } say; say "";
